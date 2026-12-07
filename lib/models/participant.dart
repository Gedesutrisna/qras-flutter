/// Model data untuk satu peserta / anggota organisasi (tabel `participants`).
class ParticipantModel {
  final int? id;
  final String name;
  final String memberId;

  const ParticipantModel({
    this.id,
    required this.name,
    required this.memberId,
  });

  ParticipantModel copyWith({
    int? id,
    String? name,
    String? memberId,
  }) {
    return ParticipantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      memberId: memberId ?? this.memberId,
    );
  }

  /// Mengubah objek peserta menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'member_id': memberId,
    };
  }

  /// Membuat objek [ParticipantModel] dari baris hasil query SQLite.
  factory ParticipantModel.fromMap(Map<String, dynamic> map) {
    return ParticipantModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      memberId: map['member_id'] as String,
    );
  }
}
