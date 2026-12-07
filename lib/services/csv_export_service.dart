import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/event.dart';
import '../models/participant_recap.dart';
import '../utils/formatter.dart';

/// Service untuk membuat file CSV daftar hadir kegiatan dan membagikannya.
class CsvExportService {
  CsvExportService._();

  /// Menghasilkan file CSV dengan kolom:
  /// `kegiatan, peserta, id_peserta, status, waktu_scan`
  /// lalu membuka share sheet sistem via `share_plus`.
  static Future<void> exportAndShare({
    required EventModel event,
    required List<ParticipantAttendanceItem> roster,
  }) async {
    final rows = <List<dynamic>>[
      ['kegiatan', 'peserta', 'id_peserta', 'status', 'waktu_scan'],
      for (final item in roster)
        [
          event.name,
          item.participant.name,
          item.participant.memberId,
          item.status.label,
          AppFormatter.formatCsvScanTime(item.scannedAt),
        ],
    ];

    final csvData = const ListToCsvConverter().convert(rows);
    final tempDir = await getTemporaryDirectory();
    final safeName = event.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final fileName =
        'daftar_hadir_${safeName.isEmpty ? 'kegiatan' : safeName}_${event.date}.csv';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsString(csvData);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Daftar Hadir - ${event.name}',
        text: 'Daftar Hadir kegiatan ${event.name} (${event.date})',
      ),
    );
  }
}
