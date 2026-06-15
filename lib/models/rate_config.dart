import 'package:tada_tracking_system/models/app_state.dart';

class RateConfig {
  final String id;
  final VisitType mode;
  final double ratePerKm;
  final double toleranceBand;
  final DateTime effectiveDate;
  final DateTime? expiryDate;
  final bool isActive;
  final String? description;

  RateConfig({
    required this.id,
    required this.mode,
    required this.ratePerKm,
    required this.toleranceBand,
    required this.effectiveDate,
    this.expiryDate,
    this.isActive = true,
    this.description,
  });

  bool get isEffective {
    final now = DateTime.now();
    final isAfterEffective = now.isAfter(effectiveDate);
    final isBeforeExpiry = expiryDate == null || now.isBefore(expiryDate!);
    return isActive && isAfterEffective && isBeforeExpiry;
  }

  RateConfig copyWith({
    String? id,
    VisitType? mode,
    double? ratePerKm,
    double? toleranceBand,
    DateTime? effectiveDate,
    DateTime? expiryDate,
    bool? isActive,
    String? description,
  }) {
    return RateConfig(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      ratePerKm: ratePerKm ?? this.ratePerKm,
      toleranceBand: toleranceBand ?? this.toleranceBand,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mode': mode.toString(),
      'ratePerKm': ratePerKm,
      'toleranceBand': toleranceBand,
      'effectiveDate': effectiveDate.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'isActive': isActive,
      'description': description,
    };
  }

  factory RateConfig.fromMap(Map<String, dynamic> map) {
    return RateConfig(
      id: map['id'] ?? '',
      mode: _parseVisitType(map['mode']),
      ratePerKm: (map['ratePerKm'] ?? 0).toDouble(),
      toleranceBand: (map['toleranceBand'] ?? 15).toDouble(),
      effectiveDate: DateTime.parse(map['effectiveDate'] ?? DateTime.now().toIso8601String()),
      expiryDate: map['expiryDate'] != null ? DateTime.parse(map['expiryDate']) : null,
      isActive: map['isActive'] ?? true,
      description: map['description'],
    );
  }

  static VisitType _parseVisitType(String? value) {
    if (value == null) return VisitType.public;
    if (value.contains('private')) return VisitType.private;
    if (value.contains('mixed')) return VisitType.mixed;
    return VisitType.public;
  }
}
