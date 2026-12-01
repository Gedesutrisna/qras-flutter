import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qras/core/app_theme.dart';
import 'package:qras/core/clock.dart';
import 'package:qras/core/responsive.dart';
import 'package:qras/data/attendance_repository.dart';
import 'package:qras/data/event_repository.dart';
import 'package:qras/data/participant_repository.dart';
import 'package:qras/domain/models/attendance.dart';
import 'package:qras/domain/models/event.dart';
import 'package:qras/domain/models/participant.dart';
import 'package:qras/domain/models/scan_result.dart';
import 'package:qras/presentation/providers/qras_provider.dart';
import 'package:qras/presentation/screens/attendance_list_screen.dart';
import 'package:qras/presentation/screens/event_form_screen.dart';
import 'package:qras/presentation/screens/event_list_screen.dart';
import 'package:qras/presentation/screens/event_qr_screen.dart';
import 'package:qras/presentation/screens/home_screen.dart';
import 'package:qras/presentation/screens/participant_screen.dart';
import 'package:qras/presentation/screens/recap_screen.dart';
import 'package:qras/presentation/screens/scan_result_screen.dart';
import 'package:qras/presentation/screens/scanner_screen.dart';

class _FakeEventRepo implements EventRepository {
  final List<EventModel> items;
  _FakeEventRepo(this.items);

  @override
  Future<EventModel> createEvent(EventModel event) async =>
      event.copyWith(id: items.length + 1);

  @override
  Future<int> deleteEvent(int id) async => 1;

  @override
  Future<List<EventModel>> getAllEvents() async => items;

  @override
  Future<EventModel?> getEventById(int id) async {
    for (final e in items) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<int> updateEvent(EventModel event) async => 1;
}

class _FakeParticipantRepo implements ParticipantRepository {
  final List<ParticipantModel> items;
  _FakeParticipantRepo(this.items);

  @override
  Future<ParticipantModel> createParticipant(
          ParticipantModel participant) async =>
      participant.copyWith(id: items.length + 1);

  @override
  Future<int> deleteParticipant(int id) async => 1;

  @override
  Future<List<ParticipantModel>> getAllParticipants() async => items;

  @override
  Future<ParticipantModel?> getParticipantById(int id) async {
    for (final p in items) {
      if (p.id == id) return p;
    }
    return null;
  }
}

class _FakeAttendanceRepo implements AttendanceRepository {
  final List<AttendanceModel> items;
  _FakeAttendanceRepo(this.items);

  @override
  Future<AttendanceModel> createAttendance(AttendanceModel attendance) async =>
      attendance.copyWith(id: items.length + 1);

  @override
  Future<List<AttendanceModel>> getAllAttendances() async => items;

  @override
  Future<List<AttendanceModel>> getAttendancesByEvent(int eventId) async =>
      items.where((a) => a.eventId == eventId).toList();

  @override
  Future<AttendanceModel?> getByEventAndParticipant(
      int eventId, int participantId) async {
    for (final a in items) {
      if (a.eventId == eventId && a.participantId == participantId) {
        return a;
      }
    }
    return null;
  }
}

Future<QrasProvider> _createPopulatedProvider() async {
  final events = [
    const EventModel(
      id: 1,
      name: 'Rapat Kerja & Evaluasi Tahunan Organisasi Mahasiswa',
      date: '2026-11-30',
      startTime: '09:00',
      secretCode: 'A7K2QX',
    ),
    const EventModel(
      id: 2,
      name: 'Pelatihan Kepemimpinan Dasar',
      date: '2026-12-02',
      startTime: '13:30',
      secretCode: 'B9M4LP',
    ),
  ];
  final participants = [
    const ParticipantModel(
      id: 1,
      name: 'Muhammad Rizky Pratama Kusuma',
      memberId: 'NIM-2401001',
    ),
    const ParticipantModel(
      id: 2,
      name: 'Siti Rahmawati',
      memberId: 'NIM-2401002',
    ),
    const ParticipantModel(
      id: 3,
      name: 'Budi Santoso',
      memberId: 'NIM-2401003',
    ),
  ];
  final attendances = [
    const AttendanceModel(
      id: 1,
      eventId: 1,
      participantId: 1,
      status: AttendanceStatus.hadir,
      scannedAt: '2026-11-30T09:05:12',
    ),
    const AttendanceModel(
      id: 2,
      eventId: 1,
      participantId: 2,
      status: AttendanceStatus.terlambat,
      scannedAt: '2026-11-30T09:18:45',
    ),
  ];

  final provider = QrasProvider(
    eventRepository: _FakeEventRepo(events),
    participantRepository: _FakeParticipantRepo(participants),
    attendanceRepository: _FakeAttendanceRepo(attendances),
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

  group('Responsive Helper Breakpoints', () {
    test('qrSideLength selalu persegi dan <= 320', () {
      expect(Responsive.qrSideLength(availableWidth: 230, screenWidth: 320), 224.0);
      expect(Responsive.qrSideLength(availableWidth: 500, screenWidth: 800), 320.0);
    });
  });

  group('Responsive Layout Verification (All Screens, 4 Sizes, Scale 1.5x)', () {
    for (final entry in viewports.entries) {
      final viewportName = entry.key;
      final size = entry.value;

      testWidgets('Semua layar aman dari overflow pada $viewportName (scale 1.5)',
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
          final ex = tester.takeException();
          if (ex is FlutterError) {
            debugPrint(ex.toStringDeep());
          }
          expect(
            ex,
            isNull,
            reason:
                '${screenEntry.key} mengalami exception/overflow pada $viewportName scale 1.5',
          );
        }
      });
    }

    testWidgets('HomeScreen aman pada font scale 1.0 dan 1.3 di 320dp & 411dp',
        (tester) async {
      final provider = await _createPopulatedProvider();

      for (final scale in [1.0, 1.3]) {
        for (final size in [const Size(320, 640), const Size(411, 891)]) {
          await _pumpAtViewport(
            tester,
            provider: provider,
            screen: const HomeScreen(),
            size: size,
            textScale: scale,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('EventQrScreen QR selalu persegi dan <= 320dp pada tablet 800dp',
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

    testWidgets(
        'Empty state & FloatingPillNav tab switch aman di 320x640 scale 1.5',
        (tester) async {
      final emptyProvider = QrasProvider(
        eventRepository: _FakeEventRepo(const []),
        participantRepository: _FakeParticipantRepo(const []),
        attendanceRepository: _FakeAttendanceRepo(const []),
        clock: FixedClock(DateTime(2026, 11, 30, 9, 5)),
      );
      await emptyProvider.loadAll();

      final emptyScreens = <Widget>[
        const HomeScreen(),
        const EventListScreen(),
        const ParticipantScreen(),
        const ScannerScreen(
          scannerPreviewOverride: ColoredBox(color: Colors.black12),
        ),
        const RecapScreen(),
      ];

      for (final screen in emptyScreens) {
        await _pumpAtViewport(
          tester,
          provider: emptyProvider,
          screen: screen,
          size: const Size(320, 640),
          textScale: 1.5,
        );
        expect(tester.takeException(), isNull);
      }

      // Uji perpindahan tab pada FloatingPillNav di HomeScreen (tab Kegiatan, Rekap, Peserta)
      await _pumpAtViewport(
        tester,
        provider: emptyProvider,
        screen: const HomeScreen(),
        size: const Size(320, 640),
        textScale: 1.5,
      );
      for (final icon in [
        Icons.event_note_rounded,
        Icons.insights_rounded,
        Icons.groups_2_rounded,
        Icons.grid_view_rounded,
      ]) {
        await tester.tap(find.byIcon(icon).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
