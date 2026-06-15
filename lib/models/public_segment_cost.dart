/// Model representing a single public transport cost entry
/// Used for tracking itemized expenses in Public Mode and Mixed Mode visits
class PublicSegmentCost {
  final String id;
  final double amount;
  final String description;
  final DateTime timestamp;

  PublicSegmentCost({
    required this.id,
    required this.amount,
    required this.description,
    required this.timestamp,
  });

  /// Create a copy with optional field updates
  PublicSegmentCost copyWith({
    String? id,
    double? amount,
    String? description,
    DateTime? timestamp,
  }) {
    return PublicSegmentCost(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Convert to JSON for backend submission
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from JSON
  factory PublicSegmentCost.fromJson(Map<String, dynamic> json) {
    return PublicSegmentCost(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  /// Validate amount is positive
  static bool isValidAmount(double? amount) {
    return amount != null && amount > 0;
  }

  /// Validate description is non-empty
  static bool isValidDescription(String? description) {
    return description != null && description.trim().isNotEmpty;
  }

  @override
  String toString() {
    return 'PublicSegmentCost(id: $id, amount: $amount, description: $description, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PublicSegmentCost &&
        other.id == id &&
        other.amount == amount &&
        other.description == description &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        amount.hashCode ^
        description.hashCode ^
        timestamp.hashCode;
  }
}
