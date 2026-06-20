// lib/features/nota_calculator/domain/entities/nota_entity.dart

import 'package:equatable/equatable.dart';

class NotaItemEntity extends Equatable {
  final int? id;
  final int? notaId;
  final String namaBarang;
  final int jumlah;
  final double hargaSatuan;
  final double subtotal;

  const NotaItemEntity({
    this.id,
    this.notaId,
    required this.namaBarang,
    required this.jumlah,
    required this.hargaSatuan,
    required this.subtotal,
  });

  NotaItemEntity copyWith({
    int? id,
    int? notaId,
    String? namaBarang,
    int? jumlah,
    double? hargaSatuan,
    double? subtotal,
  }) {
    return NotaItemEntity(
      id: id ?? this.id,
      notaId: notaId ?? this.notaId,
      namaBarang: namaBarang ?? this.namaBarang,
      jumlah: jumlah ?? this.jumlah,
      hargaSatuan: hargaSatuan ?? this.hargaSatuan,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  List<Object?> get props => [id, notaId, namaBarang, jumlah, hargaSatuan, subtotal];
}

class NotaEntity extends Equatable {
  final int? id;
  final String namaPembeli;
  final String tanggal;
  final List<NotaItemEntity> items;
  final double subtotalKeseluruhan;
  final double nilaiPpn;
  final double grandTotal;
  final bool sudahDisimpan;

  const NotaEntity({
    this.id,
    required this.namaPembeli,
    required this.tanggal,
    required this.items,
    required this.subtotalKeseluruhan,
    required this.nilaiPpn,
    required this.grandTotal,
    this.sudahDisimpan = false,
  });

  static const double tarifPpn = 0.11;

  factory NotaEntity.kosong() {
    return const NotaEntity(
      namaPembeli: '',
      tanggal: '',
      items: [],
      subtotalKeseluruhan: 0,
      nilaiPpn: 0,
      grandTotal: 0,
      sudahDisimpan: false,
    );
  }

  NotaEntity hitungUlang() {
    final subtotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.subtotal,
    );
    final ppn = subtotal * tarifPpn;
    final grand = subtotal + ppn;
    return copyWith(
      subtotalKeseluruhan: subtotal,
      nilaiPpn: ppn,
      grandTotal: grand,
    );
  }

  NotaEntity copyWith({
    int? id,
    String? namaPembeli,
    String? tanggal,
    List<NotaItemEntity>? items,
    double? subtotalKeseluruhan,
    double? nilaiPpn,
    double? grandTotal,
    bool? sudahDisimpan,
  }) {
    return NotaEntity(
      id: id ?? this.id,
      namaPembeli: namaPembeli ?? this.namaPembeli,
      tanggal: tanggal ?? this.tanggal,
      items: items ?? this.items,
      subtotalKeseluruhan: subtotalKeseluruhan ?? this.subtotalKeseluruhan,
      nilaiPpn: nilaiPpn ?? this.nilaiPpn,
      grandTotal: grandTotal ?? this.grandTotal,
      sudahDisimpan: sudahDisimpan ?? this.sudahDisimpan,
    );
  }

  @override
  List<Object?> get props => [
        id,
        namaPembeli,
        tanggal,
        items,
        subtotalKeseluruhan,
        nilaiPpn,
        grandTotal,
        sudahDisimpan,
      ];
}
