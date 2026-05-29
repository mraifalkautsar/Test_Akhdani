class ReimburseRequest {
  const ReimburseRequest({
    required this.id,
    required this.date,
    required this.mealLocation,
    required this.totalCost,
    required this.createdAt,
    this.syncedAt,
  });

  final String id;
  final DateTime date;
  final String mealLocation;
  final double totalCost;
  final DateTime createdAt;
  final DateTime? syncedAt;

  bool get isSynced => syncedAt != null;

  ReimburseRequest copyWith({DateTime? syncedAt}) {
    return ReimburseRequest(
      id: id,
      date: date,
      mealLocation: mealLocation,
      totalCost: totalCost,
      createdAt: createdAt,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mealLocation': mealLocation,
      'totalCost': totalCost,
      'createdAt': createdAt.toIso8601String(),
      'syncedAt': syncedAt?.toIso8601String(),
    };
  }

  factory ReimburseRequest.fromJson(Map<String, dynamic> json) {
    return ReimburseRequest(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      mealLocation: json['mealLocation'] as String,
      totalCost: (json['totalCost'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      syncedAt: json['syncedAt'] == null
          ? null
          : DateTime.parse(json['syncedAt'] as String),
    );
  }
}
