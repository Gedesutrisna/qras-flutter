/// Status kehadiran peserta pada sebuah kegiatan.
enum AttendanceStatus {
  hadir('Hadir'),
  terlambat('Terlambat'),
  belumHadir('Belum Hadir'),
  ditolak('Ditolak');

  final String label;
  const AttendanceStatus(this.label);

  /// Mengubah teks dari database SQLite menjadi nilai enum [AttendanceStatus].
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
