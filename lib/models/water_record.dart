/// Um consumo de água: quantidade em ml, com data e hora.
class WaterRecord {
  const WaterRecord({
    required this.id,
    required this.amountMl,
    required this.dateTime,
  });

  final int id;
  final int amountMl;
  final DateTime dateTime;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'dateTime': dateTime.toIso8601String(),
  };

  factory WaterRecord.fromJson(Map<String, dynamic> json) => WaterRecord(
    id: json['id'] as int,
    amountMl: json['amountMl'] as int,
    dateTime: DateTime.parse(json['dateTime'] as String),
  );
}
