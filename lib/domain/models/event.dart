import 'dart:convert';

class EventModel {
  final int? id;
  final String name;
  final String date; // format 'yyyy-MM-dd'
  final String startTime; // format 'HH:mm'
  final String secretCode;

  const EventModel({
    this.id,
    required this.name,
    required this.date,
    required this.startTime,
    required this.secretCode,
  });

  EventModel copyWith({
    int? id,
    String? name,
    String? date,
    String? startTime,
    String? secretCode,
  }) {
    return EventModel(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      secretCode: secretCode ?? this.secretCode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'date': date,
      'start_time': startTime,
      'secret_code': secretCode,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      date: map['date'] as String,
      startTime: map['start_time'] as String,
      secretCode: map['secret_code'] as String,
    );
  }

  /// Payload JSON untuk QR sesuai spesifikasi: `{"id": event_id, "code": "secret_code"}`
  String toQrPayload() {
    return jsonEncode({
      'id': id,
      'code': secretCode,
    });
  }
}
