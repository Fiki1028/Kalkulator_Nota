// lib/features/nota_calculator/presentation/screens/input_nota_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/pdf_generator_service.dart';
import '../../../../di/injection_container.dart';
import '../../../nota_history/presentation/screens/history_screen.dart';
import '../bloc/nota_bloc.dart';
import '../widgets/add_item_dialog.dart';

class InputNotaScreen extends StatefulWidget {
  const InputNotaScreen({super.key});

  @override
  State<InputNotaScreen> createState() => _InputNotaScreenState();
}

class _InputNotaScreenState extends State<InputNotaScreen> {
  // ── Design tokens ─────────────────────────────────────────────────────────
  static const Color _bgPrimary = Color(0xFF0D1B2A);
  static const Color _bgSurface = Color(0xFF162032);
  static const Color _bgNavy = Color(0xFF1B2A3E);
  static const Color _accentBlue = Color(0xFF4A90E2);
  static const Color _emeraldGreen = Color(0xFF10B981);
  static const Color _textPrimary = Color(0xFFE8EDF2);
  static const Color _textSubtle = Color(0xFF8A9BB0);
  static const Color _textSlate = Color(0xFF718096);
  static const Color _border = Color(0xFF2A3D54);
  static const Color _errorRed = Color(0xFFFF6B6B);

  final _namaPembeliController = TextEditingController();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Track nota tanggal to detect when nota changes (new/loaded from history)
  String _trackedTanggal = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<NotaBloc>();
      final nota = bloc.state.notaAktif;
      // Initialize with current nota, or create a fresh one
      if (nota.tanggal.isEmpty) {
        bloc.add(const NotaMulaiBaruEvent());
      } else {
        _trackedTanggal = nota.tanggal;
        _namaPembeliController.text = nota.namaPembeli;
        _namaPembeliController.selection = TextSelection.fromPosition(
          TextPosition(offset: nota.namaPembeli.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _namaPembeliController.dispose();
    super.dispose();
  }

  void _openAddItemDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => BlocProvider.value(
        value: context.read<NotaBloc>(),
        child: const AddItemDialog(),
      ),
    );
  }

  void _navigateToHistory() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (ctx, animation, _) => BlocProvider.value(
          value: context.read<NotaBloc>(),
          child: const HistoryScreen(),
        ),
        transitionsBuilder: (ctx, animation, _, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  Future<void> _handleCetak(NotaState state) async {
    if (state.notaAktif.items.isEmpty) {
      _showSnackbar('Tambahkan minimal satu item untuk mencetak.', isError: true);
      return;
    }
    await sl<PdfGeneratorService>().generateAndPrintNota(state.notaAktif);
  }

  void _handleSimpan() {
    context.read<NotaBloc>().add(const NotaSimpanEvent());
  }

  void _showSnackbar(String message,
      {bool isError = false, String? actionLabel, VoidCallback? onAction}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              color: isError ? _errorRed : _emeraldGreen,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: _textPrimary, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: _bgSurface,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isError ? _errorRed.withAlpha(80) : _emeraldGreen.withAlpha(80),
          ),
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: _emeraldGreen,
                onPressed: onAction,
              )
            : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotaBloc, NotaState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.notaAktif.tanggal != curr.notaAktif.tanggal,
      listener: (ctx, state) {
        // Sync buyer name field when nota identity changes (new nota / loaded nota)
        if (state.notaAktif.tanggal != _trackedTanggal) {
          _trackedTanggal = state.notaAktif.tanggal;
          _namaPembeliController.text = state.notaAktif.namaPembeli;
          _namaPembeliController.selection = TextSelection.fromPosition(
            TextPosition(offset: state.notaAktif.namaPembeli.length),
          );
        }

        if (state.status == NotaStatus.failure &&
            state.pesanError != null) {
          _showSnackbar(state.pesanError!, isError: true);
        }

        if (state.status == NotaStatus.saved &&
            state.pesanSukses != null) {
          _showSnackbar(
            state.pesanSukses!,
            actionLabel: 'Nota Baru',
            onAction: () =>
                context.read<NotaBloc>().add(const NotaMulaiBaruEvent()),
          );
        }
      },
      builder: (ctx, state) {
        final nota = state.notaAktif;
        final isLoading = state.status == NotaStatus.loading;
        final hasItems = nota.items.isNotEmpty;

        return Scaffold(
          backgroundColor: _bgPrimary,
          resizeToAvoidBottomInset: true,
          appBar: _buildAppBar(nota.tanggal),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Buyer Name Field (fixed at top) ───────────────────
              _buildBuyerNameField(ctx),

              // ── Item Count Chip ───────────────────────────────────
              if (hasItems) _buildItemCountBar(nota.items.length),

              // ── Item List or Empty State ──────────────────────────
              Expanded(
                child: hasItems
                    ? _buildItemList(ctx, state)
                    : _buildEmptyState(),
              ),
            ],
          ),
          bottomNavigationBar: _buildStickyBottomBar(ctx, state, isLoading),
          floatingActionButton: FloatingActionButton(
            onPressed: _openAddItemDialog,
            backgroundColor: _emeraldGreen,
            foregroundColor: Colors.white,
            elevation: 6,
            shape: const CircleBorder(),
            tooltip: 'Tambah Barang',
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        );
      },
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(String tanggal) {
    return AppBar(
      backgroundColor: _bgNavy,
      elevation: 0,
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Kalkulator Nota',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          if (tanggal.isNotEmpty)
            Text(
              tanggal,
              style: const TextStyle(
                color: _textSubtle,
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.history_rounded, color: _accentBlue),
          tooltip: 'Riwayat Nota',
          onPressed: _navigateToHistory,
        ),
        IconButton(
          icon: const Icon(Icons.note_add_outlined, color: _accentBlue),
          tooltip: 'Buat Nota Baru',
          onPressed: () =>
              context.read<NotaBloc>().add(const NotaMulaiBaruEvent()),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ── Buyer Name Field ────────────────────────────────────────────────────────

  Widget _buildBuyerNameField(BuildContext ctx) {
    return Container(
      color: _bgNavy,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: TextField(
        controller: _namaPembeliController,
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(color: _textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Nama Pembeli (opsional)',
          hintStyle: TextStyle(color: _textSlate.withAlpha(180), fontSize: 13),
          prefixIcon:
              const Icon(Icons.person_rounded, color: _accentBlue, size: 20),
          filled: true,
          fillColor: _bgPrimary,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _accentBlue, width: 1.5),
          ),
        ),
        onChanged: (v) =>
            ctx.read<NotaBloc>().add(NotaSetNamaPembeliEvent(v)),
      ),
    );
  }

  // ── Item Count Bar ──────────────────────────────────────────────────────────

  Widget _buildItemCountBar(int count) {
    return Container(
      color: _bgPrimary,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Row(
        children: [
          const Icon(Icons.shopping_basket_outlined,
              color: _textSubtle, size: 14),
          const SizedBox(width: 6),
          Text(
            '$count item dalam nota',
            style: const TextStyle(color: _textSubtle, fontSize: 12),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _openAddItemDialog,
            child: const Row(
              children: [
                Icon(Icons.add_circle_outline_rounded,
                    color: _emeraldGreen, size: 14),
                SizedBox(width: 4),
                Text(
                  'Tambah lagi',
                  style: TextStyle(
                    color: _emeraldGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty State ─────────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1.0),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutBack,
            builder: (_, value, child) =>
                Transform.scale(scale: value, child: child),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    _accentBlue.withAlpha(60),
                    _bgSurface,
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: _border),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 48,
                color: _accentBlue,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Nota Masih Kosong',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ketuk tombol + untuk menambahkan\nbarang ke dalam nota',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textSubtle, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: _openAddItemDialog,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('Tambah Barang Pertama'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _emeraldGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── Item List ───────────────────────────────────────────────────────────────

  Widget _buildItemList(BuildContext ctx, NotaState state) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      itemCount: state.notaAktif.items.length,
      itemBuilder: (_, index) {
        final item = state.notaAktif.items[index];
        return _ItemCard(
          index: index,
          namaBarang: item.namaBarang,
          hargaSatuan: item.hargaSatuan,
          jumlah: item.jumlah,
          subtotal: item.subtotal,
          currencyFormat: _currencyFormat,
          onIncrement: () => ctx.read<NotaBloc>().add(
                NotaUpdateItemEvent(
                  index: index,
                  namaBarang: item.namaBarang,
                  jumlah: item.jumlah + 1,
                  hargaSatuan: item.hargaSatuan,
                ),
              ),
          onDecrement: () {
            if (item.jumlah > 1) {
              ctx.read<NotaBloc>().add(
                    NotaUpdateItemEvent(
                      index: index,
                      namaBarang: item.namaBarang,
                      jumlah: item.jumlah - 1,
                      hargaSatuan: item.hargaSatuan,
                    ),
                  );
            }
          },
          onDelete: () =>
              ctx.read<NotaBloc>().add(NotaHapusItemEvent(index)),
        );
      },
    );
  }

  // ── Sticky Bottom Bar ───────────────────────────────────────────────────────

  Widget _buildStickyBottomBar(
    BuildContext ctx,
    NotaState state,
    bool isLoading,
  ) {
    final nota = state.notaAktif;
    final hasItems = nota.items.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        color: _bgNavy,
        border: Border(top: BorderSide(color: _border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Financial Summary ───────────────────────────────
              _SummaryRow(
                label: 'Subtotal',
                value: _currencyFormat.format(nota.subtotalKeseluruhan),
                valueColor: _textPrimary,
                labelColor: _textSubtle,
              ),
              const SizedBox(height: 5),
              _SummaryRow(
                label: 'PPN (11%)',
                value: _currencyFormat.format(nota.nilaiPpn),
                valueColor: _textSubtle,
                labelColor: _textSubtle,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _border.withAlpha(0),
                        _border,
                        _border.withAlpha(0),
                      ],
                    ),
                  ),
                ),
              ),
              _SummaryRow(
                label: 'Grand Total',
                value: _currencyFormat.format(nota.grandTotal),
                valueColor: _emeraldGreen,
                labelColor: _textPrimary,
                labelFontSize: 15,
                valueFontSize: 18,
                isBold: true,
              ),

              const SizedBox(height: 14),

              // ── Action Buttons ──────────────────────────────────
              Row(
                children: [
                  // Cetak / Preview PDF
                  Expanded(
                    child: OutlinedButton(
                      onPressed: hasItems && !isLoading
                          ? () => _handleCetak(state)
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _accentBlue,
                        side: BorderSide(
                          color: hasItems && !isLoading
                              ? _accentBlue
                              : _border,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.print_rounded, size: 17),
                          SizedBox(width: 6),
                          Text('Cetak',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Simpan Nota
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: hasItems && !isLoading ? _handleSimpan : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            hasItems && !isLoading ? _emeraldGreen : _border,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.save_rounded, size: 17),
                                SizedBox(width: 6),
                                Text(
                                  'Simpan Nota',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Item Card Widget ─────────────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  static const Color _bgSurface = Color(0xFF162032);
  static const Color _accentBlue = Color(0xFF4A90E2);
  static const Color _emeraldGreen = Color(0xFF10B981);
  static const Color _textPrimary = Color(0xFFE8EDF2);
  static const Color _textSubtle = Color(0xFF8A9BB0);
  static const Color _border = Color(0xFF2A3D54);
  static const Color _errorRed = Color(0xFFFF6B6B);

  final int index;
  final String namaBarang;
  final double hargaSatuan;
  final int jumlah;
  final double subtotal;
  final NumberFormat currencyFormat;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onDelete;

  const _ItemCard({
    required this.index,
    required this.namaBarang,
    required this.hargaSatuan,
    required this.jumlah,
    required this.subtotal,
    required this.currencyFormat,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Index Badge ─────────────────────────────────────
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF1A365D),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: _accentBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // ── Item Info ───────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    namaBarang,
                    style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${currencyFormat.format(hargaSatuan)} / pcs',
                    style: const TextStyle(
                      color: _textSubtle,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          size: 12, color: Color(0xFF10B981)),
                      const SizedBox(width: 4),
                      Text(
                        currencyFormat.format(subtotal),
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

            const SizedBox(width: 6),

            // ── Controls (Delete + Qty Counter) ────────────────
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Delete
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _errorRed.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: _errorRed,
                      size: 17,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Qty counter row
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1B2A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _InlineCounterBtn(
                        icon: Icons.remove_rounded,
                        onTap: onDecrement,
                        enabled: jumlah > 1,
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '$jumlah',
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _InlineCounterBtn(
                        icon: Icons.add_rounded,
                        onTap: onIncrement,
                        enabled: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Inline Counter Button ────────────────────────────────────────────────────

class _InlineCounterBtn extends StatelessWidget {
  static const Color _emeraldGreen = Color(0xFF10B981);
  static const Color _border = Color(0xFF2A3D54);

  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _InlineCounterBtn({
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled
              ? _emeraldGreen.withAlpha(38)
              : const Color(0xFF1B2A3E),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(
          icon,
          size: 15,
          color: enabled ? _emeraldGreen : _border,
        ),
      ),
    );
  }
}

// ─── Summary Row Widget ───────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;
  final double labelFontSize;
  final double valueFontSize;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.labelColor,
    this.labelFontSize = 13,
    this.valueFontSize = 14,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: labelFontSize,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: valueFontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
