// lib/core/services/pdf_generator_service.dart

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../features/nota_calculator/domain/entities/nota_entity.dart';

class PdfGeneratorService {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String _formatRupiah(double value) => _currencyFormat.format(value);

  Future<void> generateAndPrintNota(NotaEntity nota) async {
    final pdfBytes = await _buildPdfBytes(nota);
    await Printing.layoutPdf(
      onLayout: (_) async => pdfBytes,
      name: 'Nota_${nota.namaPembeli}_${nota.tanggal}',
    );
  }

  Future<Uint8List> generatePdfBytes(NotaEntity nota) async {
    return _buildPdfBytes(nota);
  }

  Future<Uint8List> _buildPdfBytes(NotaEntity nota) async {
    final doc = pw.Document();

    final courierFont = await PdfGoogleFonts.robotoMonoRegular();
    final courierBoldFont = await PdfGoogleFonts.robotoMonoBold();

    const double receiptWidth = 80 * PdfPageFormat.mm;
    const pageFormat = PdfPageFormat(
      receiptWidth,
      double.infinity,
      marginAll: 6 * PdfPageFormat.mm,
    );

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _buildHeader(nota, courierBoldFont, courierFont),
              pw.SizedBox(height: 4),
              _buildDivider(),
              pw.SizedBox(height: 4),
              _buildItemsTable(nota, courierFont, courierBoldFont),
              pw.SizedBox(height: 4),
              _buildDivider(),
              pw.SizedBox(height: 4),
              _buildSummary(nota, courierFont, courierBoldFont),
              pw.SizedBox(height: 4),
              _buildDivider(),
              pw.SizedBox(height: 6),
              _buildFooter(courierFont),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  pw.Widget _buildHeader(
    NotaEntity nota,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          'KALKULATOR NOTA',
          style: pw.TextStyle(font: boldFont, fontSize: 12),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          '================================',
          style: pw.TextStyle(font: regularFont, fontSize: 8),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 4),
        _buildLabelValue(
          'Pembeli',
          nota.namaPembeli.isEmpty ? '-' : nota.namaPembeli,
          regularFont,
          boldFont,
        ),
        _buildLabelValue('Tanggal', nota.tanggal, regularFont, boldFont),
        pw.SizedBox(height: 2),
      ],
    );
  }

  pw.Widget _buildLabelValue(
    String label,
    String value,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: regularFont, fontSize: 8),
        ),
        pw.Text(
          ': $value',
          style: pw.TextStyle(font: boldFont, fontSize: 8),
        ),
      ],
    );
  }

  pw.Widget _buildDivider() {
    return pw.Text(
      '- - - - - - - - - - - - - - - - - -',
      style: const pw.TextStyle(fontSize: 8),
      textAlign: pw.TextAlign.center,
    );
  }

  pw.Widget _buildItemsTable(
    NotaEntity nota,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          children: [
            pw.Expanded(
              flex: 4,
              child: pw.Text(
                'Nama Barang',
                style: pw.TextStyle(font: boldFont, fontSize: 7),
              ),
            ),
            pw.SizedBox(
              width: 24,
              child: pw.Text(
                'Qty',
                style: pw.TextStyle(font: boldFont, fontSize: 7),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Expanded(
              flex: 3,
              child: pw.Text(
                'Harga',
                style: pw.TextStyle(font: boldFont, fontSize: 7),
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.Expanded(
              flex: 3,
              child: pw.Text(
                'Subtotal',
                style: pw.TextStyle(font: boldFont, fontSize: 7),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 3),
        ...nota.items.map(
          (item) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Text(
                  item.namaBarang,
                  style: pw.TextStyle(font: boldFont, fontSize: 8),
                  maxLines: 2,
                ),
                pw.Row(
                  children: [
                    pw.Expanded(flex: 4, child: pw.SizedBox()),
                    pw.SizedBox(
                      width: 24,
                      child: pw.Text(
                        '${item.jumlah}x',
                        style: pw.TextStyle(font: regularFont, fontSize: 7),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        _formatRupiah(item.hargaSatuan),
                        style: pw.TextStyle(font: regularFont, fontSize: 7),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        _formatRupiah(item.subtotal),
                        style: pw.TextStyle(font: regularFont, fontSize: 7),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildSummary(
    NotaEntity nota,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _buildSummaryRow(
          'Subtotal',
          _formatRupiah(nota.subtotalKeseluruhan),
          regularFont,
          boldFont,
          isBold: false,
        ),
        pw.SizedBox(height: 2),
        _buildSummaryRow(
          'PPN (11%)',
          _formatRupiah(nota.nilaiPpn),
          regularFont,
          boldFont,
          isBold: false,
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          '================================',
          style: pw.TextStyle(font: regularFont, fontSize: 8),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 3),
        _buildSummaryRow(
          'GRAND TOTAL',
          _formatRupiah(nota.grandTotal),
          regularFont,
          boldFont,
          isBold: true,
          fontSize: 10,
        ),
      ],
    );
  }

  pw.Widget _buildSummaryRow(
    String label,
    String value,
    pw.Font regularFont,
    pw.Font boldFont, {
    bool isBold = false,
    double fontSize = 8,
  }) {
    final style = pw.TextStyle(
      font: isBold ? boldFont : regularFont,
      fontSize: fontSize,
    );
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value, style: style),
      ],
    );
  }

  pw.Widget _buildFooter(pw.Font regularFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          'Terima kasih atas pembelian Anda!',
          style: pw.TextStyle(font: regularFont, fontSize: 7),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          '* Simpan struk ini sebagai bukti pembelian *',
          style: pw.TextStyle(font: regularFont, fontSize: 6),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }
}
