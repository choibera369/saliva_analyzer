import 'package:flutter/material.dart';

enum PhCategory { acidic, normal, alkaline }

class PhResult {
  final double value;
  final String patientName;
  final DateTime timestamp;

  const PhResult({
    required this.value,
    required this.patientName,
    required this.timestamp,
  });

  PhCategory get category {
    if (value < 6.5) return PhCategory.acidic;
    if (value > 7.4) return PhCategory.alkaline;
    return PhCategory.normal;
  }

  Color get statusColor {
    switch (category) {
      case PhCategory.acidic:
        return const Color(0xFFEF5350);
      case PhCategory.normal:
        return const Color(0xFF66BB6A);
      case PhCategory.alkaline:
        return const Color(0xFF42A5F5);
    }
  }

  String get statusLabel {
    switch (category) {
      case PhCategory.acidic:
        return 'Acidez elevada';
      case PhCategory.normal:
        return 'Rango normal';
      case PhCategory.alkaline:
        return 'Alcalinidad elevada';
    }
  }

  String get interpretation {
    switch (category) {
      case PhCategory.acidic:
        return 'El pH salival está por debajo del rango saludable. '
            'Esto puede indicar mayor riesgo de caries dental, erosión del esmalte '
            'o reflujo ácido. Se recomienda evaluación clínica adicional y ajuste '
            'en hábitos alimenticios.';
      case PhCategory.normal:
        return 'El pH salival se encuentra dentro del rango fisiológico normal '
            '(6.5 – 7.4). La saliva cumple adecuadamente su función protectora '
            'del esmalte dental y equilibrio bacteriano bucal.';
      case PhCategory.alkaline:
        return 'El pH salival está por encima del rango saludable. '
            'Puede estar asociado a hiposialia, síndrome de Sjögren u otras '
            'condiciones sistémicas. Se recomienda seguimiento con el especialista.';
    }
  }

  /// Returns a mock pH value for demo purposes
  static PhResult mock(String patientName) {
    // Cycle through different values based on name length for variety
    final mockValues = [6.2, 6.8, 7.1, 7.6, 5.9, 7.3];
    final index = patientName.length % mockValues.length;
    return PhResult(
      value: mockValues[index],
      patientName: patientName,
      timestamp: DateTime.now(),
    );
  }
}
