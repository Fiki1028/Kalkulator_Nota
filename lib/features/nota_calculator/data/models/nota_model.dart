// lib/features/nota_calculator/data/models/nota_model.dart

import '../../domain/entities/nota_entity.dart';

class NotaItemModel extends NotaItemEntity {
  const NotaItemModel({
    super.id,
    super.notaId,
    required super.namaBarang,
    required super.jumlah,
    required super.hargaSatuan,
    required super.subtotal,
  });

  factory NotaItemModel.fromEntity(NotaItemEntity entity) {
    return NotaItemModel(
      id: entity.id,
      notaId: entity.notaId,
      namaBarang: entity.namaBarang,
      jumlah: entity.jumlah,
      hargaSatuan: entity.hargaSatuan,
      subtotal: entity.subtotal,
    );
  }

  factory NotaItemModel.fromMap(Map<String, dynamic> map) {
    return NotaItemModel(
      id: map['id'] as int?,
      notaId: map['nota_id'] as int?,
      namaBarang: map['nama_barang'] as String,
      jumlah: map['jumlah'] as int,
      hargaSatuan: (map['harga_satuan'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (notaId != null) 'nota_id': notaId,
      'nama_barang': namaBarang,
      'jumlah': jumlah,
      'harga_satuan': hargaSatuan,
      'subtotal': subtotal,
    };
  }

  NotaItemEntity toEntity() {
    return NotaItemEntity(
      id: id,
      notaId: notaId,
      namaBarang: namaBarang,
      jumlah: jumlah,
      hargaSatuan: hargaSatuan,
      subtotal: subtotal,
    );
  }
}

class NotaModel extends NotaEntity {
  const NotaModel({
    super.id,
    required super.namaPembeli,
    required super.tanggal,
    required super.items,
    required super.subtotalKeseluruhan,
    required super.nilaiPpn,
    required super.grandTotal,
    super.sudahDisimpan,
  });

  factory NotaModel.fromEntity(NotaEntity entity) {
    return NotaModel(
      id: entity.id,
      namaPembeli: entity.namaPembeli,
      tanggal: entity.tanggal,
      items: entity.items,
      subtotalKeseluruhan: entity.subtotalKeseluruhan,
      nilaiPpn: entity.nilaiPpn,
      grandTotal: entity.grandTotal,
      sudahDisimpan: entity.sudahDisimpan,
    );
  }

  factory NotaModel.fromMap(
    Map<String, dynamic> map,
    List<NotaItemModel> items,
  ) {
    return NotaModel(
      id: map['id'] as int?,
      namaPembeli: map['nama_pembeli'] as String,
      tanggal: map['tanggal'] as String,
      items: items,
      subtotalKeseluruhan: (map['subtotal_keseluruhan'] as num).toDouble(),
      nilaiPpn: (map['nilai_ppn'] as num).toDouble(),
      grandTotal: (map['grand_total'] as num).toDouble(),
      sudahDisimpan: (map['sudah_disimpan'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama_pembeli': namaPembeli,
      'tanggal': tanggal,
      'subtotal_keseluruhan': subtotalKeseluruhan,
      'nilai_ppn': nilaiPpn,
      'grand_total': grandTotal,
      'sudah_disimpan': sudahDisimpan ? 1 : 0,
    };
  }

  NotaEntity toEntity() {
    return NotaEntity(
      id: id,
      namaPembeli: namaPembeli,
      tanggal: tanggal,
      items: items,
      subtotalKeseluruhan: subtotalKeseluruhan,
      nilaiPpn: nilaiPpn,
      grandTotal: grandTotal,
      sudahDisimpan: sudahDisimpan,
    );
  }
}
