// lib/features/nota_calculator/presentation/widgets/add_item_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/nota_bloc.dart';

class AddItemDialog extends StatefulWidget {
  const AddItemDialog({super.key});

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog>
    with SingleTickerProviderStateMixin {
  static const Color _emeraldGreen = Color(0xFF10B981);
  static const Color _slateGrey = Color(0xFF718096);
  static const Color _accentBlue = Color(0xFF4A90E2);
  static const Color _surface = Color(0xFF162032);
  static const Color _navyAccent = Color(0xFF1B2A3E);
  static const Color _border = Color(0xFF2A3D54);
  static const Color _textPrimary = Color(0xFFE8EDF2);
  static const Color _textSubtle = Color(0xFF8A9BB0);

  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _nameFocus = FocusNode();
  final _hargaFocus = FocusNode();

  int _qty = 1;

  late final AnimationController _animController;
  late final Animation<double> _scaleAnim;

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();
    _hargaController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _animController.dispose();
    _namaController.dispose();
    _hargaController.dispose();
    _nameFocus.dispose();
    _hargaFocus.dispose();
    super.dispose();
  }

  double get _parsedHarga {
    final raw = _hargaController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(raw) ?? 0.0;
  }

  double get _subtotalPreview => _parsedHarga * _qty;

  void _incrementQty() => setState(() => _qty++);

  void _decrementQty() {
    if (_qty > 1) setState(() => _qty--);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final harga = _parsedHarga;
    if (harga <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Harga satuan harus lebih dari Rp 0'),
          backgroundColor: _surface,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    context.read<NotaBloc>().add(
          NotaTambahItemEvent(
            namaBarang: _namaController.text.trim(),
            jumlah: _qty,
            hargaSatuan: harga,
          ),
        );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Dialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ─────────────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _emeraldGreen.withAlpha(31),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_shopping_cart_rounded,
                        color: _emeraldGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tambah Barang',
                            style: TextStyle(
                              color: _textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Isi detail barang di bawah ini',
                            style: TextStyle(color: _textSubtle, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, color: _slateGrey),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                      splashRadius: 18,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Nama Barang ─────────────────────────────────────
                TextFormField(
                  controller: _namaController,
                  focusNode: _nameFocus,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  style:
                      const TextStyle(color: _textPrimary, fontSize: 14),
                  decoration: _buildInputDecoration(
                    label: 'Nama Barang',
                    hint: 'cth: Beras Premium 5kg',
                    icon: Icons.inventory_2_rounded,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Nama barang tidak boleh kosong';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_hargaFocus),
                ),

                const SizedBox(height: 16),

                // ── Harga Satuan ────────────────────────────────────
                TextFormField(
                  controller: _hargaController,
                  focusNode: _hargaFocus,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style:
                      const TextStyle(color: _textPrimary, fontSize: 14),
                  decoration: _buildInputDecoration(
                    label: 'Harga Satuan (Rp)',
                    hint: 'cth: 75000',
                    icon: Icons.payments_rounded,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Harga satuan wajib diisi';
                    }
                    final h = double.tryParse(
                        v.replaceAll(RegExp(r'[^0-9]'), ''));
                    if (h == null || h <= 0) {
                      return 'Masukkan harga yang valid (> 0)';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _hargaFocus.unfocus(),
                ),

                const SizedBox(height: 20),

                // ── Qty Counter ─────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _navyAccent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.format_list_numbered_rounded,
                          color: _accentBlue, size: 20),
                      const SizedBox(width: 10),
                      const Text(
                        'Jumlah (Qty)',
                        style: TextStyle(color: _textSubtle, fontSize: 13),
                      ),
                      const Spacer(),
                      _CounterButton(
                        icon: Icons.remove_rounded,
                        onTap: _decrementQty,
                        enabled: _qty > 1,
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          '$_qty',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _CounterButton(
                        icon: Icons.add_rounded,
                        onTap: _incrementQty,
                        enabled: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── Subtotal Preview ────────────────────────────────
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _subtotalPreview > 0
                        ? _emeraldGreen.withAlpha(20)
                        : _navyAccent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _subtotalPreview > 0
                          ? _emeraldGreen.withAlpha(60)
                          : _border,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Preview Subtotal',
                        style: TextStyle(color: _textSubtle, fontSize: 12),
                      ),
                      Text(
                        _subtotalPreview > 0
                            ? _currencyFormat.format(_subtotalPreview)
                            : '—',
                        style: TextStyle(
                          color: _subtotalPreview > 0
                              ? _emeraldGreen
                              : _textSubtle,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Action Buttons ──────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _slateGrey,
                          side: BorderSide(
                              color: _slateGrey.withAlpha(80)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Batal',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _emeraldGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding:
                              const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Tambah Item',
                              style: TextStyle(
                                  fontSize: 14,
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
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon:
          Icon(icon, color: _accentBlue, size: 20),
      labelStyle:
          const TextStyle(color: _slateGrey, fontSize: 13),
      hintStyle:
          TextStyle(color: _slateGrey.withAlpha(150), fontSize: 13),
      filled: true,
      fillColor: _navyAccent,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: _accentBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color(0xFFFF6B6B)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: Color(0xFFFF6B6B), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 14),
    );
  }
}

// ─── Counter Button ───────────────────────────────────────────────────────────

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _CounterButton({
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled
              ? const Color(0xFF10B981).withAlpha(38)
              : const Color(0xFF2A3D54),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? const Color(0xFF10B981).withAlpha(100)
                : const Color(0xFF2A3D54),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? const Color(0xFF10B981)
              : const Color(0xFF4A5568),
        ),
      ),
    );
  }
}
