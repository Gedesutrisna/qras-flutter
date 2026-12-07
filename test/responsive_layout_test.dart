import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qras/models/attendance.dart';
import 'package:qras/models/attendance_status.dart';
import 'package:qras/models/event.dart';
import 'package:qras/models/participant.dart';
import 'package:qras/models/scan_result.dart';
import 'package:qras/providers/qras_provider.dart';
import 'package:qras/screens/attendance_list_screen.dart';
import 'package:qras/screens/event_form_screen.dart';
import 'package:qras/screens/event_list_screen.dart';
import 'package:qras/screens/event_qr_screen.dart';
import 'package:qras/screens/home_screen.dart';
import 'package:qras/screens/participant_screen.dart';
import 'package:qras/screens/recap_screen.dart';
import 'package:qras/screens/scan_result_screen.dart';
import 'package:qras/screens/scanner_screen.dart';
import 'package:qras/services/database_service.dart';
import 'package:qras/theme/app_theme.dart';
import 'package:qras/utils/clock.dart';
import 'package:qras/utils/responsive.dart';

class _FakeDatabaseService extends DatabaseService {
  final List<EventModel> events;
  final List<ParticipantModel> participants;
  final List<AttendanceModel> attendances;
  final bool shouldThrowOnLoad;

  _FakeDatabaseService({
    this.events = const [],
    this.participants = const [],
    this.attendances = const [],
    this.shouldThrowOnLoad = false,
  }) : super.protected();

  @override
  Future<List<EventModel>> getAllEvents() async {
    if (shouldThrowOnLoad) throw Exception('Simulasi error SQLite');
    return events;
  }

  @override
  Future<List<ParticipantModel>> getAllParticipants() async {
    if (shouldThrowOnLoad) throw Exception('Simulasi error SQLite');
    return participants;
  }

  @override
  Future<List<AttendanceModel>> getAllAttendances() async {
    if (shouldThrowOnLoad) throw Exception('Simulasi error SQLite');
    return attendances;
  }
}

Future<QrasProvider> _createPopulatedProvider() async {
  final db = _FakeDatabaseService(
    events: const [
      EventModel(
        id: 1,
        name: 'Rapat Kerja & Evaluasi Tahunan Organisasi Mahasiswa',
        date: '2026-11-30',
        startTime: '09:00',
        secretCode: 'A7K2QX',
      ),
      EventModel(
        id: 2,
        name: 'Pelatihan Kepemimpinan Dasar',
        date: '2026-12-02',
        startTime: '13:30',
        secretCode: 'B9M4LP',
      ),
    ],
    participants: const [
      ParticipantModel(
        id: 1,
        name: 'Muhammad Rizky Pratama Kusuma',
        memberId: 'NIM-2401001',
      ),
      ParticipantModel(
        id: 2,
        name: 'Siti Rahmawati',
        memberId: 'NIM-2401002',
      ),
      ParticipantModel(
        id: 3,
        name: 'Budi Santoso',
        memberId: 'NIM-2401003',
      ),
    ],
    attendances: const [
      AttendanceModel(
        id: 1,
        eventId: 1,
        participantId: 1,
        status: AttendanceStatus.hadir,
        scannedAt: '2026-11-30T09:05:12',
      ),
      AttendanceModel(
        id: 2,
        eventId: 1,
        participantId: 2,
        status: AttendanceStatus.terlambat,
        scannedAt: '2026-11-30T09:18:45',
      ),
    ],
  );

  final provider = QrasProvider(
    databaseService: db,
    clock: FixedClock(DateTime(2026, 11, 30, 9, 5)),
  );
  await provider.loadAll();
  return provider;
}

Future<void> _pumpAtViewport(
  WidgetTester tester, {
  required QrasProvider provider,
  required Widget screen,
  required Size size,
  required double textScale,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ChangeNotifierProvider<QrasProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              padding: const EdgeInsets.only(top: 24, bottom: 20),
            ),
            child: child!,
          );
        },
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  const viewports = <String, Size>{
    'compact_320x640': Size(320, 640),
    'medium_360x800': Size(360, 800),
    'medium_411x891': Size(411, 891),
    'tablet_800x1280': Size(800, 1280),
  };

  const sampleEvent = EventModel(
    id: 1,
    name: 'Rapat Kerja & Evaluasi Tahunan Organisasi Mahasiswa',
    date: '2026-11-30',
    startTime: '09:00',
    secretCode: 'A7K2QX',
  );

  const sampleParticipant = ParticipantModel(
    id: 1,
    name: 'Muhammad Rizky Pratama Kusuma',
    memberId: 'NIM-2401001',
  );

  final sampleScanResult = ScanEvaluationResult.accepted(
    status: AttendanceStatus.hadir,
    message: 'Kehadiran berhasil dicatat tepat waktu',
    event: sampleEvent,
    participant: sampleParticipant,
    scannedAt: DateTime(2026, 11, 30, 9, 5, 12),
  );

  group('Helper Responsif & Breakpoint', () {
    test('qrSideLength selalu persegi dan maksimum 320 dp', () {
      expect(
          Responsive.qrSideLength(availableWidth: 230, screenWidth: 320), 224.0);
      expect(
          Responsive.qrSideLength(availableWidth: 500, screenWidth: 800), 320.0);
    });
  });

  group('Verifikasi Layout Responsif Semua Layar', () {
    for (final entry in viewports.entries) {
      final viewportName = entry.key;
      final size = entry.value;

      testWidgets('Semua layar bebas overflow pada $viewportName skala 1.5x',
          (tester) async {
        final provider = await _createPopulatedProvider();

        final screens = <String, Widget Function()>{
          'HomeScreen': () => const HomeScreen(),
          'EventListScreen': () => const EventListScreen(),
          'EventListScreen_Embedded': () =>
              const Scaffold(body: EventListScreen(isEmbedded: true)),
          'EventFormScreen': () => const EventFormScreen(),
          'EventQrScreen': () => const EventQrScreen(event: sampleEvent),
          'ParticipantScreen': () => const ParticipantScreen(),
          'ParticipantScreen_Embedded': () =>
              const Scaffold(body: ParticipantScreen(isEmbedded: true)),
          'ScannerScreen': () => const ScannerScreen(
                scannerPreviewOverride: ColoredBox(color: Colors.black12),
              ),
          'ScanResultScreen': () => ScanResultScreen(result: sampleScanResult),
          'AttendanceListScreen': () =>
              const AttendanceListScreen(event: sampleEvent),
          'RecapScreen': () => const RecapScreen(),
          'RecapScreen_Embedded': () =>
              const Scaffold(body: RecapScreen(isEmbedded: true)),
        };

        for (final screenEntry in screens.entries) {
          await _pumpAtViewport(
            tester,
            provider: provider,
            screen: screenEntry.value(),
            size: size,
            textScale: 1.5,
          );
          expect(
            tester.takeException(),
            isNull,
            reason:
                '${screenEntry.key} mengalami overflow pada $viewportName skala 1.5',
          );
        }
      });
    }

    testWidgets('EventQrScreen menampilkan QR persegi <= 320 dp pada tablet',
        (tester) async {
      final provider = await _createPopulatedProvider();
      await _pumpAtViewport(
        tester,
        provider: provider,
        screen: const EventQrScreen(event: sampleEvent),
        size: const Size(800, 1280),
        textScale: 1.0,
      );
      expect(tester.takeException(), isNull);

      final qrBox = tester.getSize(find.byType(QrImageView));
      expect(qrBox.width, equals(qrBox.height));
      expect(qrBox.width, lessThanOrEqualTo(320.0));
    });

    testWidgets('Empty state & Error state tampil tanpa overflow di 320x640',
        (tester) async {
      final errorProvider = QrasProvider(
        databaseService: _FakeDatabaseService(shouldThrowOnLoad: true),
      );
      await errorProvider.loadAll();

      for (final screen in [
        const HomeScreen(),
        const EventListScreen(),
        const ParticipantScreen(),
        const RecapScreen(),
      ]) {
        await _pumpAtViewport(
          tester,
          provider: errorProvider,
          screen: screen,
          size: const Size(320, 640),
          textScale: 1.5,
        );
        await tester.scrollUntilVisible(
          find.text('Coba Lagi'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Coba Lagi'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
