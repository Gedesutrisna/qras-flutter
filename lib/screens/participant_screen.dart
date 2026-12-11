import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/participant.dart';
import '../providers/qras_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/black_circle_button.dart';
import '../widgets/initial_avatar.dart';
import '../widgets/outlined_pill_button.dart';
import '../widgets/pastel_card.dart';
import '../widgets/state_views.dart';

class ParticipantScreen extends StatefulWidget {
  final bool isEmbedded;

  const ParticipantScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  State<ParticipantScreen> createState() => _ParticipantScreenState();
}

class _ParticipantScreenState extends State<ParticipantScreen> {
  String _searchQuery = '';

  Future<void> _showParticipantFormSheet({ParticipantModel? existing}) async {
    final isEditing = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final memberIdCtrl = TextEditingController(text: existing?.memberId ?? '');
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceWhite,
      constraints: const BoxConstraints(
        maxWidth: Responsive.maxContentWidth,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
        return GestureDetector(
          onTap: () => FocusScope.of(sheetCtx).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SafeArea(
            child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 24),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEditing ? 'Ubah Data Peserta' : 'Tambah Peserta Baru',
                          style: AppTheme.headingLarge(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BlackCircleButton.whiteHeader(
                        icon: Icons.close_rounded,
                        size: 38,
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isEditing
                        ? 'Perbarui nama lengkap atau ID anggota peserta.'
                        : 'Daftarkan anggota organisasi agar dapat memilih nama saat scan QR.',
                    style: AppTheme.bodySmall(),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap Peserta',
                      hintText: 'Contoh: Siti Rahmawati',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Nama peserta wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: memberIdCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'ID Anggota / NIM',
                      hintText: 'Contoh: NIM-240101',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'ID Anggota / NIM wajib diisi';
                      }
                      final provider = context.read<QrasProvider>();
                      if (provider.isMemberIdDuplicate(
                        trimmed,
                        excludeParticipantId: existing?.id,
                      )) {
                        return 'ID Anggota "$trimmed" sudah terdaftar';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: BlackCircleButton(
                      icon: isEditing
                          ? Icons.check_rounded
                          : Icons.person_add_alt_1_rounded,
                      label: isEditing ? 'Simpan Perubahan' : 'Tambahkan Peserta',
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        try {
                          final provider = context.read<QrasProvider>();
                          final data = ParticipantModel(
                            id: existing?.id,
                            name: nameCtrl.text.trim(),
                            memberId: memberIdCtrl.text.trim(),
                          );
                          if (isEditing) {
                            await provider.updateParticipant(data);
                          } else {
                            await provider.addParticipant(data);
                          }
                          if (sheetCtx.mounted) {
                            Navigator.of(sheetCtx).pop();
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Gagal menyimpan peserta: $e'),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }

  Future<void> _confirmDeleteParticipant(ParticipantModel participant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Hapus Peserta?', style: AppTheme.headingMedium()),
        content: SingleChildScrollView(
          child: Text(
            'Hapus "${participant.name}" (${participant.memberId}) beserta riwayat kehadirannya?',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
        ),
        actions: [
          OutlinedPillButton(
            label: 'Batal',
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          BlackCircleButton(
            icon: Icons.delete_outline_rounded,
            label: 'Hapus',
            backgroundColor: AppTheme.statusDitolakText,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && participant.id != null) {
      try {
        await context.read<QrasProvider>().deleteParticipant(participant.id!);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus peserta: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QrasProvider>();
    final allParticipants = provider.participants;
    final cardPad = Responsive.cardPadding(context);

    final filtered = allParticipants.where((p) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.memberId.toLowerCase().contains(q);
    }).toList();

    final content = GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: SafeArea(
        child: ListView(
        padding: Responsive.pagePadding(
          context,
          hasFloatingNav: widget.isEmbedded,
        ),
        children: [
          if (!widget.isEmbedded)
            Row(
              children: [
                BlackCircleButton.whiteHeader(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: BlackCircleButton(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Tambah',
                      onPressed: () => _showParticipantFormSheet(),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  ClampedTextScale(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.pastelLavender,
                        borderRadius:
                            BorderRadius.circular(AppTheme.pillRadius),
                      ),
                      child: Text(
                        'Database Lokal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall(
                          color: AppTheme.inkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  BlackCircleButton(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Tambah',
                    onPressed: () => _showParticipantFormSheet(),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'Kelola\nPeserta',
            style: AppTheme.headingXL(),
          ),
          const SizedBox(height: 8),
          Text(
            'Total ${allParticipants.length} anggota terdaftar untuk pemindaian QR kehadiran.',
            style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 18),
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: const InputDecoration(
              hintText: 'Cari nama atau ID anggota...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 18),
          if (provider.isLoading)
            const LoadingStateView(message: 'Memuat daftar peserta...')
          else if (provider.errorMessage != null)
            ErrorStateCard(
              message: provider.errorMessage!,
              onRetry: provider.loadAll,
            )
          else if (filtered.isEmpty)
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: EdgeInsets.symmetric(
                horizontal: cardPad,
                vertical: 32,
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppTheme.pastelLavender,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.groups_2_rounded,
                      size: 36,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    allParticipants.isEmpty
                        ? 'Belum Ada Peserta'
                        : 'Peserta Tidak Ditemukan',
                    textAlign: TextAlign.center,
                    style: AppTheme.headingMedium(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    allParticipants.isEmpty
                        ? 'Tambahkan peserta terlebih dahulu agar dapat melakukan scan QR kegiatan.'
                        : 'Coba kata kunci pencarian lain.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium(color: AppTheme.textSecondary),
                  ),
                  if (allParticipants.isEmpty) ...[
                    const SizedBox(height: 18),
                    BlackCircleButton(
                      icon: Icons.add_rounded,
                      label: 'Tambah Peserta Pertama',
                      onPressed: () => _showParticipantFormSheet(),
                    ),
                  ],
                ],
              ),
            )
          else
            PastelCard(
              backgroundColor: AppTheme.surfaceWhite,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: 72,
                  endIndent: 20,
                ),
                itemBuilder: (context, index) {
                  final p = filtered[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: cardPad,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        InitialAvatar(
                          name: p.name,
                          colorSeed: p.id ?? index,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.bodyLarge(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ID: ${p.memberId}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.bodySmall(),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ubah Peserta',
                          onPressed: () =>
                              _showParticipantFormSheet(existing: p),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: AppTheme.inkPrimary,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus Peserta',
                          onPressed: () => _confirmDeleteParticipant(p),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.statusDitolakText,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      ),
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: content,
    );
  }
}
