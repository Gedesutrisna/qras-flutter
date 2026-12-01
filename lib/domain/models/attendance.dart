enum AttendanceStatus {
  hadir('Hadir'),
  terlambat('Terlambat'),
  belumHadir('Belum Hadir'),
  ditolak('Ditolak');

  final String label;
  const AttendanceStatus(this.label);

  static AttendanceStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'hadir':
        return AttendanceStatus.hadir;
      case 'terlambat':
        return AttendanceStatus.terlambat;
      case 'ditolak':
        return AttendanceStatus.ditolak;
      default:
        return AttendanceStatus.belumHadir;
    }
  }
}

class AttendanceModel {
  final int? id;
  final int eventId;
  final int participantId;
  final AttendanceStatus status;
  final String scannedAt; // ISO-8601 string

  const AttendanceModel({
    this.id,
    required this.eventId,
    required this.participantId,
    required this.status,
    required this.scannedAt,
  });

  AttendanceModel copyWith({
    int? id,
    int? eventId,
    int? participantId,
    AttendanceStatus? status,
    String? scannedAt,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      participantId: participantId ?? this.participantId,
      status: status ?? this.status,
      scannedAt: scannedAt ?? this.scannedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'event_id': eventId,
      'participant_id': participantId,
      'status': status.label,
      'scanned_at': scannedAt,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] as int?,
      eventId: map['event_id'] as int,
      participantId: map['participant_id'] as int,
      status: AttendanceStatus.fromString(map['status'] as String),
      scannedAt: map['scanned_at'] as String,
    );
  }
}
