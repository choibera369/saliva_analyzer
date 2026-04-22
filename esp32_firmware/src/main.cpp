/*
 * ESP32 Saliva pH Sensor Firmware
 *
 * Hardware:
 *   - Analog pH sensor module (e.g. SEN0161 or DFRobot pH meter v2)
 *   - Signal output → GPIO 34 (ADC1_CH6, input-only pin)
 *   - Sensor VCC → 3.3V, GND → GND
 *
 * Calibration:
 *   - pH 7.00 buffer solution should read ~2.5V → ~3102 ADC counts
 *   - pH 4.00 buffer solution should read ~3.0V → ~3723 ADC counts
 *   - Adjust PH_OFFSET and VOLTAGE_PER_PH if readings drift
 *
 * Endpoint:
 *   POST http://<SERVER_IP>:<SERVER_PORT>/api/ph
 *   Body: {"patient":"","ph":6.82,"raw_adc":2890,"timestamp":12345}
 */

#include <WiFi.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>

// ── WiFi credentials ──────────────────────────────────────────────────────────
const char* WIFI_SSID     = "chuck";
const char* WIFI_PASSWORD = "kj121612";

// ── Server endpoint (Flutter app host IP) ─────────────────────────────────────
const char* SERVER_IP   = "192.168.1.154";
const int   SERVER_PORT = 8080;
const char* API_PATH    = "/api/ph";

// ── Sensor configuration ──────────────────────────────────────────────────────
const int   PH_SENSOR_PIN   = 34;
const int   ADC_RESOLUTION  = 4095;       // 12-bit ADC
const float ADC_VREF        = 3.3f;       // ESP32 reference voltage
const float PH_NEUTRAL_V    = 1.65f;      // Sensor voltage at pH 7.00
const float VOLTAGE_PER_PH  = 0.18f;      // Nernst slope (~59 mV/pH at 25°C)
const float PH_OFFSET       = 0.0f;       // Fine-tune after calibration
const int   ADC_SAMPLES     = 10;         // Oversampling for noise reduction

// ── Timing ────────────────────────────────────────────────────────────────────
const unsigned long POST_INTERVAL_MS = 3000;
unsigned long lastPostTime = 0;

// ── Forward declarations ──────────────────────────────────────────────────────
void connectWiFi();
int  readAdcAveraged(int pin, int samples);
float adcToVoltage(int adcValue);
float voltageToPh(float voltage);
void printDebug(int rawAdc, float voltage, float ph);
void postPhReading(float ph, int rawAdc);

// ─────────────────────────────────────────────────────────────────────────────

void setup() {
  Serial.begin(115200);
  delay(500);

  Serial.println("\n[pH Sensor] Booting...");

  analogReadResolution(12);
  analogSetAttenuation(ADC_11db);  // 0–3.3V input range on ADC1

  connectWiFi();
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("[WiFi] Connection lost — reconnecting...");
    connectWiFi();
    return;
  }

  unsigned long now = millis();
  if (now - lastPostTime >= POST_INTERVAL_MS) {
    lastPostTime = now;

    int   rawAdc  = readAdcAveraged(PH_SENSOR_PIN, ADC_SAMPLES);
    float voltage = adcToVoltage(rawAdc);
    float ph      = voltageToPh(voltage);

    printDebug(rawAdc, voltage, ph);
    postPhReading(ph, rawAdc);
  }
}

// ── ADC helpers ───────────────────────────────────────────────────────────────

int readAdcAveraged(int pin, int samples) {
  long sum = 0;
  for (int i = 0; i < samples; i++) {
    sum += analogRead(pin);
    delay(5);
  }
  return (int)(sum / samples);
}

float adcToVoltage(int adcValue) {
  return (adcValue / (float)ADC_RESOLUTION) * ADC_VREF;
}

float voltageToPh(float voltage) {
  // pH = 7.0 + (V_neutral - V_sensor) / slope
  float ph = 7.0f + (PH_NEUTRAL_V - voltage) / VOLTAGE_PER_PH + PH_OFFSET;
  return constrain(ph, 0.0f, 14.0f);
}

// ── HTTP POST ─────────────────────────────────────────────────────────────────

void postPhReading(float ph, int rawAdc) {
  HTTPClient http;
  String url = String("http://") + SERVER_IP + ":" + SERVER_PORT + API_PATH;

  http.begin(url);
  http.addHeader("Content-Type", "application/json");
  http.setTimeout(5000);

  StaticJsonDocument<128> doc;
  doc["ph"]        = serialized(String(ph, 2));
  doc["raw_adc"]   = rawAdc;
  doc["timestamp"] = millis();

  String body;
  serializeJson(doc, body);

  int httpCode = http.POST(body);

  if (httpCode > 0) {
    Serial.printf("[HTTP] POST %s → %d\n", url.c_str(), httpCode);
    if (httpCode == HTTP_CODE_OK || httpCode == HTTP_CODE_CREATED) {
      Serial.println("[HTTP] Server acknowledged reading.");
    }
  } else {
    Serial.printf("[HTTP] POST failed: %s\n", http.errorToString(httpCode).c_str());
  }

  http.end();
}

// ── WiFi ──────────────────────────────────────────────────────────────────────

void connectWiFi() {
  Serial.printf("[WiFi] Connecting to %s", WIFI_SSID);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 20) {
    delay(500);
    Serial.print(".");
    attempts++;
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("\n[WiFi] Connected. IP: %s\n", WiFi.localIP().toString().c_str());
  } else {
    Serial.println("\n[WiFi] Failed to connect. Will retry on next loop.");
  }
}

// ── Debug output ──────────────────────────────────────────────────────────────

void printDebug(int rawAdc, float voltage, float ph) {
  Serial.println("─────────────────────────────");
  Serial.printf("  Raw ADC  : %d / %d\n", rawAdc, ADC_RESOLUTION);
  Serial.printf("  Voltage  : %.3f V\n", voltage);
  Serial.printf("  pH       : %.2f\n", ph);
  Serial.printf("  Uptime   : %lu ms\n", millis());

  // Visual pH indicator on serial
  Serial.print("  Scale    : [");
  int bar = (int)(ph / 14.0f * 20);
  for (int i = 0; i < 20; i++) Serial.print(i == bar ? "|" : "-");
  Serial.println("]  0──7──14");
}
