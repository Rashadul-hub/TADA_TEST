class OdometerReading {
  final String id;
  final double readingValue;
  final String? photoPath;
  final DateTime timestamp;
  final bool isValidated;
  final String? validationError;

  OdometerReading({
    required this.id,
    required this.readingValue,
    this.photoPath,
    required this.timestamp,
    this.isValidated = false,
    this.validationError,
  });

  OdometerReading copyWith({
    String? id,
    double? readingValue,
    String? photoPath,
    DateTime? timestamp,
    bool? isValidated,
    String? validationError,
  }) {
    return OdometerReading(
      id: id ?? this.id,
      readingValue: readingValue ?? this.readingValue,
      photoPath: photoPath ?? this.photoPath,
      timestamp: timestamp ?? this.timestamp,
      isValidated: isValidated ?? this.isValidated,
      validationError: validationError ?? this.validationError,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'readingValue': readingValue,
      'photoPath': photoPath,
      'timestamp': timestamp.toIso8601String(),
      'isValidated': isValidated,
      'validationError': validationError,
    };
  }

  factory OdometerReading.fromMap(Map<String, dynamic> map) {
    return OdometerReading(
      id: map['id'] as String,
      readingValue: map['readingValue'] as double,
      photoPath: map['photoPath'] as String?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      isValidated: map['isValidated'] as bool? ?? false,
      validationError: map['validationError'] as String?,
    );
  }
}
