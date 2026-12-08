/// Um lembrete semanal: horário, dias da semana, mensagem e se está ativo.
class Reminder {
  const Reminder({
    required this.id,
    required this.hour,
    required this.minute,
    required this.weekdays,
    required this.message,
    this.active = true,
  });

  final int id;
  final int hour;
  final int minute;

  /// Dias no padrão do Dart: 1 = segunda ... 7 = domingo.
  final Set<int> weekdays;
  final String message;
  final bool active;

  static const weekdayNames = {
    DateTime.monday: 'Seg',
    DateTime.tuesday: 'Ter',
    DateTime.wednesday: 'Qua',
    DateTime.thursday: 'Qui',
    DateTime.friday: 'Sex',
    DateTime.saturday: 'Sáb',
    DateTime.sunday: 'Dom',
  };

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get weekdaysLabel {
    if (weekdays.length == 7) return 'Todos os dias';
    final sorted = weekdays.toList()..sort();
    return sorted.map((d) => weekdayNames[d]).join(', ');
  }

  Reminder copyWith({int? id, bool? active}) => Reminder(
    id: id ?? this.id,
    hour: hour,
    minute: minute,
    weekdays: weekdays,
    message: message,
    active: active ?? this.active,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'hour': hour,
    'minute': minute,
    'weekdays': weekdays.toList()..sort(),
    'message': message,
    'active': active,
  };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
    id: json['id'] as int,
    hour: json['hour'] as int,
    minute: json['minute'] as int,
    weekdays: (json['weekdays'] as List).cast<int>().toSet(),
    message: json['message'] as String,
    active: json['active'] as bool,
  );
}
