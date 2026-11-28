/// Represents a single daily health and wellness entry stored in SQLite.
class HealthRecord {
  final int? id;
  final String date; // Stored in YYYY-MM-DD format
  final int steps;
  final int calories;
  final int water; // Water intake in millilitres (ml)

  const HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  /// Converts this [HealthRecord] into a Map for SQLite storage.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'date': date,
      'steps': steps,
      'calories': calories,
      'water': water,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Creates a [HealthRecord] from a SQLite row Map.
  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'] as int?,
      date: map['date'] as String,
      steps: map['steps'] as int,
      calories: map['calories'] as int,
      water: map['water'] as int,
    );
  }

  /// Returns a copy of this record with the specified fields updated.
  HealthRecord copyWith({
    int? id,
    String? date,
    int? steps,
    int? calories,
    int? water,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      calories: calories ?? this.calories,
      water: water ?? this.water,
    );
  }
}
