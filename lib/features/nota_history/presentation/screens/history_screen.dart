// lib/features/nota_history/presentation/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/services/pdf_generator_service.dart';
import '../../../../di/injection_container.dart';
import '../../../nota_calculator/domain/entities/nota_entity.dart';
import '../../../nota_calculator/presentation/bloc/nota_bloc.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // ── Design tokens ─────────────────────────────────────────────────────────
  static const Color _bgPrimary = Color(0xFF0D1B2A);
  static const Color _bgSurface = Color(0xFF162032);
  static const Color _bgNavy = Color(0xFF1B2A3E);
  static const Color _accentBlue = Color(0xFF4A90E2);
  static const Color _emeraldGreen = Color(0xFF10B981);
  static const Color _textPrimary = Color(0xFFE8EDF2);
  static const Color _textSubtle = Color(0xFF8A9BB0);
  static const Color _border = Color(0xFF2A3D54);
  static const Color _errorRed = Color(0xFFFF6B6B);

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotaBloc>().add(const NotaMuatSemuaEvent());
    });
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  String _buildNotaNumber(NotaEntity nota) {
    try {
      final parsed = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID')
          .parse(nota.tanggal);
      final dateStr = DateFormat('yyyyMMdd').format(parsed);
      final idStr = (nota.id ?? 0).toString().padLeft(4, '0');
      return 'NOTA-$dateStr-$idStr';
    } catch (_) {
      final idStr = (nota.id ?? 0).toString().padLeft(6, '0');
      return 'NOTA-$idStr';
    }
  }

  void _openPdfPreview(BuildContext context, NotaEntity nota) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (ctx, animation, _) => _PdfPreviewPage(
          nota: nota,
          notaNumber: _buildNotaNumber(nota),
          pdfService: sl<PdfGeneratorService>(),
        ),
        transitionsBuilder: (ctx, animation, _, child) {
          return FadeTransition(
            opacity:
                CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    String notaNumber,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: _bgSurface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _errorRed.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.delete_forever_rounded,
                        color: _errorRed, size: 28),
              ),
              const SizedBox(height: 16),
              const Text(
                'Hapus Nota?',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$notaNumber akan dihapus secara permanen dan tidak dapat dikembalikan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _textSubtle,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textSubtle,
                        side: BorderSide(
                            color: _textSubtle.withAlpha(80)),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _errorRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Hapus',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPrimary,
      appBar: AppBar(
        backgroundColor: _bgNavy,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: _accentBlue, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Column(
          children: [
            Text(
              'Riwayat Nota',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Ketuk untuk preview · Geser untuk hapus',
              style: TextStyle(color: _textSubtle, fontSize: 10),
            ),
          ],
        ),
      ),
      body: BlocConsumer<NotaBloc, NotaState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (ctx, state) {
          if (state.status == NotaStatus.failure &&
              state.pesanError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: _errorRed, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(state.pesanError!,
                          style: const TextStyle(color: _textPrimary)),
                    ),
                  ],
                ),
                backgroundColor: _bgSurface,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
          if ((state.status == NotaStatus.success ||
                  state.status == NotaStatus.saved) &&
              state.pesanSukses != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: _emeraldGreen, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(state.pesanSukses!,
                          style: const TextStyle(color: _textPrimary)),
                    ),
                  ],
                ),
                backgroundColor: _bgSurface,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        },
        builder: (ctx, state) {
          if (state.status == NotaStatus.loading &&
              state.semuaNota.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: _accentBlue,
                strokeWidth: 2.5,
              ),
            );
          }

          if (state.semuaNota.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              // Summary header chip
              _buildSummaryHeader(state.semuaNota),
              // List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: state.semuaNota.length,
                  itemBuilder: (_, index) =>
                      _buildNotaCard(ctx, state.semuaNota[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryHeader(List<NotaEntity> notas) {
    final totalGrand =
        notas.fold<double>(0.0, (sum, n) => sum + n.grandTotal);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      color: _bgNavy,
      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _accentBlue.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded,
                    color: _accentBlue, size: 14),
                const SizedBox(width: 5),
                Text(
                  '${notas.length} Nota',
                  style: const TextStyle(
                      color: _accentBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Total Keseluruhan',
                  style: TextStyle(color: _textSubtle, fontSize: 10)),
              Text(
                _currencyFormat.format(totalGrand),
                style: const TextStyle(
                  color: _emeraldGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: _bgSurface,
              shape: BoxShape.circle,
              border: Border.all(color: _border),
            ),
            child: const Icon(Icons.history_toggle_off_rounded,
                size: 46, color: _accentBlue),
          ),
          const SizedBox(height: 22),
          const Text(
            'Belum Ada Riwayat',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Simpan nota pertama Anda dari\nhalaman Kalkulator Nota',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: _textSubtle, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Buat Nota Sekarang'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _accentBlue,
              side: const BorderSide(color: _accentBlue, width: 1.5),
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotaCard(BuildContext ctx, NotaEntity nota) {
    final notaNumber = _buildNotaNumber(nota);

    return Dismissible(
      key: ValueKey('nota-${nota.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: _errorRed.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _errorRed.withAlpha(80)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_sweep_rounded,
                color: _errorRed, size: 26),
            SizedBox(height: 4),
            Text(
              'Hapus',
              style: TextStyle(
                color: _errorRed,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) => _confirmDelete(ctx, notaNumber),
      onDismissed: (_) {
        if (nota.id != null) {
          ctx.read<NotaBloc>().add(NotaHapusEvent(nota.id!));
        }
      },
      child: GestureDetector(
        onTap: () => _openPdfPreview(ctx, nota),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: _bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ── Receipt Icon ──────────────────────────────
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A365D),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: _accentBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),

                // ── Nota Info ─────────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notaNumber,
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nota.namaPembeli.isEmpty
                            ? 'Tanpa nama pembeli'
                            : nota.namaPembeli,
                        style: TextStyle(
                          color: nota.namaPembeli.isEmpty
                              ? _textSubtle.withAlpha(150)
                              : _textSubtle,
                          fontSize: 12,
                          fontStyle: nota.namaPembeli.isEmpty
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 11, color: _textSubtle),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              nota.tanggal,
                              style: const TextStyle(
                                color: _textSubtle,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _emeraldGreen.withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${nota.items.length} item',
                              style: const TextStyle(
                                color: _emeraldGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _currencyFormat.format(nota.grandTotal),
                            style: const TextStyle(
                              color: _emeraldGreen,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Action Icons ──────────────────────────────
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ActionIcon(
                      icon: Icons.picture_as_pdf_rounded,
                      color: _accentBlue,
                      tooltip: 'Preview PDF',
                      onTap: () => _openPdfPreview(ctx, nota),
                    ),
                    const SizedBox(height: 6),
                    _ActionIcon(
                      icon: Icons.delete_outline_rounded,
                      color: _errorRed,
                      tooltip: 'Hapus',
                      onTap: () async {
                        final confirmed =
                            await _confirmDelete(ctx, notaNumber);
                        if (confirmed && nota.id != null) {
                          // ignore: use_build_context_synchronously
                          ctx
                              .read<NotaBloc>()
                              .add(NotaHapusEvent(nota.id!));
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Action Icon Button ───────────────────────────────────────────────────────

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
      ),
    );
  }
}

// ─── PDF Preview Page ─────────────────────────────────────────────────────────

class _PdfPreviewPage extends StatelessWidget {
  static const Color _bgPrimary = Color(0xFF0D1B2A);
  static const Color _bgNavy = Color(0xFF1B2A3E);
  static const Color _accentBlue = Color(0xFF4A90E2);
  static const Color _emeraldGreen = Color(0xFF10B981);
  static const Color _textPrimary = Color(0xFFE8EDF2);
  static const Color _textSubtle = Color(0xFF8A9BB0);

  final NotaEntity nota;
  final String notaNumber;
  final PdfGeneratorService pdfService;

  const _PdfPreviewPage({
    required this.nota,
    required this.notaNumber,
    required this.pdfService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPrimary,
      appBar: AppBar(
        backgroundColor: _bgNavy,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: _accentBlue, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          children: [
            Text(
              notaNumber,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              nota.tanggal,
              style:
                  const TextStyle(color: _textSubtle, fontSize: 10),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: _emeraldGreen),
            tooltip: 'Bagikan / Cetak',
            onPressed: () async {
              await pdfService.generateAndPrintNota(nota);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: PdfPreview(
        build: (_) => pdfService.generatePdfBytes(nota),
        allowPrinting: true,
        allowSharing: true,
        canChangePageFormat: false,
        canChangeOrientation: false,
        pdfFileName: '$notaNumber.pdf',
        previewPageMargin: const EdgeInsets.all(10),
        scrollViewDecoration: const BoxDecoration(
          color: _bgPrimary,
        ),
        loadingWidget: const Center(
          child: CircularProgressIndicator(
            color: _accentBlue,
            strokeWidth: 2.5,
          ),
        ),
        onError: (ctx, error) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Color(0xFFFF6B6B), size: 40),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat PDF:\n$error',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _textSubtle, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
