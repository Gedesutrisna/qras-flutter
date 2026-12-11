import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/attendance_rules.dart';
import '../models/event.dart';
import '../providers/qras_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/responsive.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';

class EventFormScreen extends StatefulWidget {
  final EventModel? existingEvent;

  const EventFormScreen({
    super.key,
    this.existingEvent,
  });

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _isSaving = false;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEvent;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _codeController = TextEditingController(
      text: existing?.secretCode ??
          AppFormatter.generateSecretCode(
            length: AttendanceRules.panjangKodeRahasiaDefault,
          ),
    );

    if (existing != null) {
      final dt = AppFormatter.parseEventDateTime(
        existing.date,
        existing.startTime,
      );
      _selectedDate = DateTime(dt.year, dt.month, dt.day);
      _selectedTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
    } else {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
      _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _regenerateCode() {
    setState(() {
      _codeController.text = AppFormatter.generateSecretCode(
        length: AttendanceRules.panjangKodeRahasiaDefault,
      );
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final provider = context.read<QrasProvider>();
      final event = EventModel(
        id: widget.existingEvent?.id,
        name: _nameController.text.trim(),
        date: AppFormatter.toIsoDate(_selectedDate),
        startTime: _formatTimeOfDay(_selectedTime),
        secretCode: _codeController.text.trim().toUpperCase(),
      );

      if (_isEditing) {
        await provider.updateEvent(event);
      } else {
        await provider.addEvent(event);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan kegiatan: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isoDate = AppFormatter.toIsoDate(_selectedDate);
    final timeStr = _formatTimeOfDay(_selectedTime);
    final isCompact = Responsive.isCompact(context);
    final textScale = Responsive.textScaleOf(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: Responsive.pagePadding(context),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BlackCircleButton.whiteHeader(
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: ClampedTextScale(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.pastelButter,
                            borderRadius:
                                BorderRadius.circular(AppTheme.pillRadius),
                          ),
                          child: Text(
                            _isEditing ? 'Ubah Kegiatan' : 'Kegiatan Baru',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodySmall(
                              color: AppTheme.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  _isEditing
                      ? 'Perbarui\nKegiatan'
                      : 'Buat Kegiatan\nOrganisasi',
                  style: AppTheme.headingXL(),
                ),
                const SizedBox(height: 8),
                Text(
                  'Atur jadwal dan kode rahasia QR untuk validasi kehadiran peserta.',
                  style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 24),
                PastelCard(
                  backgroundColor: AppTheme.surfaceWhite,
                  padding: EdgeInsets.all(isCompact ? 16 : 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nama Kegiatan',
                        style: AppTheme.bodyMedium(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Rapat Evaluasi Bulanan',
                          prefixIcon: Icon(Icons.event_note_rounded),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama kegiatan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final shouldStack = constraints.maxWidth < 280 ||
                              (isCompact && textScale >= 1.35);

                          final dateCard = PastelCard(
                            backgroundColor: AppTheme.pastelPeriwinkle,
                            hasBorder: false,
                            borderRadius: 22,
                            padding: const EdgeInsets.all(16),
                            onTap: _pickDate,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 16,
                                      color: AppTheme.inkPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Tanggal',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall(
                                          color: AppTheme.inkPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppFormatter.formatShortDate(isoDate),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.bodyLarge(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );

                          final timeCard = PastelCard(
                            backgroundColor: AppTheme.pastelPeach,
                            hasBorder: false,
                            borderRadius: 22,
                            padding: const EdgeInsets.all(16),
                            onTap: _pickTime,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time_filled_rounded,
                                      size: 16,
                                      color: AppTheme.inkPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Jam Mulai',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall(
                                          color: AppTheme.inkPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '$timeStr WIB',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.bodyLarge(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (shouldStack) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                dateCard,
                                const SizedBox(height: 10),
                                timeCard,
                              ],
                            );
                          }

                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: dateCard),
                                const SizedBox(width: 12),
                                Expanded(child: timeCard),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Kode Rahasia QR',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.bodyMedium(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _regenerateCode,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                  color: AppTheme.inkPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Acak Ulang',
                                  style: AppTheme.bodySmall(
                                    color: AppTheme.inkPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (value) {
                          final upper = value.toUpperCase();
                          if (upper != value) {
                            _codeController.value =
                                _codeController.value.copyWith(
                              text: upper,
                              selection: TextSelection.collapsed(
                                offset: upper.length,
                              ),
                            );
                          }
                        },
                        decoration: const InputDecoration(
                          hintText: '6 karakter alfanumerik (misal: A7K2QX)',
                          prefixIcon: Icon(Icons.key_rounded),
                        ),
                        validator: (val) {
                          final trimmed = val?.trim().toUpperCase() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Kode rahasia wajib diisi';
                          }
                          if (trimmed.length <
                              AttendanceRules.panjangKodeRahasiaMinimal) {
                            return 'Kode rahasia minimal ${AttendanceRules.panjangKodeRahasiaMinimal} karakter';
                          }
                          if (!RegExp(r'^[A-Z0-9]+$').hasMatch(trimmed)) {
                            return 'Gunakan huruf besar dan angka saja';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      PastelCard(
                        backgroundColor: AppTheme.pastelSage,
                        hasBorder: false,
                        borderRadius: 18,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 20,
                              color: AppTheme.statusHadirText,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                AttendanceRules.deskripsiAturanWaktu(),
                                style: AppTheme.bodySmall(
                                  color: AppTheme.statusHadirText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ResponsiveActionRow(
                  firstFlex: 1,
                  secondFlex: 2,
                  spacing: 12,
                  first: OutlinedPillButton(
                    label: 'Batal',
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                  ),
                  second: BlackCircleButton(
                    icon: Icons.check_rounded,
                    label: _isSaving
                        ? 'Menyimpan...'
                        : (_isEditing
                            ? 'Simpan Perubahan'
                            : 'Simpan Kegiatan'),
                    onPressed: _isSaving ? null : _saveEvent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
