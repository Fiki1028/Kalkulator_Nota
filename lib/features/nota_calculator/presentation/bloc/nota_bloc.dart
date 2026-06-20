// lib/features/nota_calculator/presentation/bloc/nota_bloc.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../data/datasources/nota_local_data_source.dart';
import '../../domain/entities/nota_entity.dart';

// ─── EVENTS ──────────────────────────────────────────────────────────────────

abstract class NotaEvent extends Equatable {
  const NotaEvent();
  @override
  List<Object?> get props => [];
}

class NotaMulaiBaruEvent extends NotaEvent {
  const NotaMulaiBaruEvent();
}

class NotaSetNamaPembeliEvent extends NotaEvent {
  final String nama;
  const NotaSetNamaPembeliEvent(this.nama);
  @override
  List<Object?> get props => [nama];
}

class NotaTambahItemEvent extends NotaEvent {
  final String namaBarang;
  final int jumlah;
  final double hargaSatuan;

  const NotaTambahItemEvent({
    required this.namaBarang,
    required this.jumlah,
    required this.hargaSatuan,
  });

  @override
  List<Object?> get props => [namaBarang, jumlah, hargaSatuan];
}

class NotaUpdateItemEvent extends NotaEvent {
  final int index;
  final String namaBarang;
  final int jumlah;
  final double hargaSatuan;

  const NotaUpdateItemEvent({
    required this.index,
    required this.namaBarang,
    required this.jumlah,
    required this.hargaSatuan,
  });

  @override
  List<Object?> get props => [index, namaBarang, jumlah, hargaSatuan];
}

class NotaHapusItemEvent extends NotaEvent {
  final int index;
  const NotaHapusItemEvent(this.index);
  @override
  List<Object?> get props => [index];
}

class NotaSimpanEvent extends NotaEvent {
  const NotaSimpanEvent();
}

class NotaMuatSemuaEvent extends NotaEvent {
  const NotaMuatSemuaEvent();
}

class NotaPilihEvent extends NotaEvent {
  final NotaEntity nota;
  const NotaPilihEvent(this.nota);
  @override
  List<Object?> get props => [nota];
}

class NotaHapusEvent extends NotaEvent {
  final int id;
  const NotaHapusEvent(this.id);
  @override
  List<Object?> get props => [id];
}

// ─── STATE ───────────────────────────────────────────────────────────────────

enum NotaStatus { initial, loading, success, failure, saved }

class NotaState extends Equatable {
  final NotaStatus status;
  final NotaEntity notaAktif;
  final List<NotaEntity> semuaNota;
  final String? pesanError;
  final String? pesanSukses;

  const NotaState({
    this.status = NotaStatus.initial,
    required this.notaAktif,
    this.semuaNota = const [],
    this.pesanError,
    this.pesanSukses,
  });

  factory NotaState.initial() {
    return NotaState(
      status: NotaStatus.initial,
      notaAktif: NotaEntity.kosong(),
    );
  }

  NotaState copyWith({
    NotaStatus? status,
    NotaEntity? notaAktif,
    List<NotaEntity>? semuaNota,
    String? pesanError,
    String? pesanSukses,
    bool clearError = false,
    bool clearSukses = false,
  }) {
    return NotaState(
      status: status ?? this.status,
      notaAktif: notaAktif ?? this.notaAktif,
      semuaNota: semuaNota ?? this.semuaNota,
      pesanError: clearError ? null : (pesanError ?? this.pesanError),
      pesanSukses: clearSukses ? null : (pesanSukses ?? this.pesanSukses),
    );
  }

  @override
  List<Object?> get props => [
        status,
        notaAktif,
        semuaNota,
        pesanError,
        pesanSukses,
      ];
}

// ─── BLOC ────────────────────────────────────────────────────────────────────

class NotaBloc extends Bloc<NotaEvent, NotaState> {
  final NotaLocalDataSource _dataSource;

  NotaBloc({required NotaLocalDataSource dataSource})
      : _dataSource = dataSource,
        super(NotaState.initial()) {
    on<NotaMulaiBaruEvent>(_onMulaiBaru);
    on<NotaSetNamaPembeliEvent>(_onSetNamaPembeli);
    on<NotaTambahItemEvent>(_onTambahItem);
    on<NotaUpdateItemEvent>(_onUpdateItem);
    on<NotaHapusItemEvent>(_onHapusItem);
    on<NotaSimpanEvent>(_onSimpan);
    on<NotaMuatSemuaEvent>(_onMuatSemua);
    on<NotaPilihEvent>(_onPilih);
    on<NotaHapusEvent>(_onHapus);
  }

  String _tanggalSekarang() {
    return DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(DateTime.now());
  }

  void _onMulaiBaru(NotaMulaiBaruEvent event, Emitter<NotaState> emit) {
    final notaBaru = NotaEntity.kosong().copyWith(
      tanggal: _tanggalSekarang(),
    );
    emit(state.copyWith(
      status: NotaStatus.initial,
      notaAktif: notaBaru,
      clearError: true,
      clearSukses: true,
    ));
  }

  void _onSetNamaPembeli(
    NotaSetNamaPembeliEvent event,
    Emitter<NotaState> emit,
  ) {
    final updated = state.notaAktif
        .copyWith(namaPembeli: event.nama)
        .hitungUlang();
    emit(state.copyWith(
      notaAktif: updated,
      status: NotaStatus.success,
      clearError: true,
    ));
  }

  void _onTambahItem(NotaTambahItemEvent event, Emitter<NotaState> emit) {
    if (event.namaBarang.trim().isEmpty) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Nama barang tidak boleh kosong.',
      ));
      return;
    }
    if (event.jumlah <= 0) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Jumlah harus lebih dari 0.',
      ));
      return;
    }
    if (event.hargaSatuan <= 0) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Harga satuan harus lebih dari 0.',
      ));
      return;
    }

    final subtotal = event.jumlah * event.hargaSatuan;
    final itemBaru = NotaItemEntity(
      namaBarang: event.namaBarang.trim(),
      jumlah: event.jumlah,
      hargaSatuan: event.hargaSatuan,
      subtotal: subtotal,
    );

    final updatedItems = [...state.notaAktif.items, itemBaru];
    final updatedNota = state.notaAktif
        .copyWith(items: updatedItems)
        .hitungUlang();

    emit(state.copyWith(
      status: NotaStatus.success,
      notaAktif: updatedNota,
      clearError: true,
    ));
  }

  void _onUpdateItem(NotaUpdateItemEvent event, Emitter<NotaState> emit) {
    final items = List<NotaItemEntity>.from(state.notaAktif.items);

    if (event.index < 0 || event.index >= items.length) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Indeks item tidak valid.',
      ));
      return;
    }

    if (event.namaBarang.trim().isEmpty || event.jumlah <= 0 || event.hargaSatuan <= 0) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Data item tidak valid. Periksa kembali nama, jumlah, dan harga.',
      ));
      return;
    }

    final subtotal = event.jumlah * event.hargaSatuan;
    items[event.index] = items[event.index].copyWith(
      namaBarang: event.namaBarang.trim(),
      jumlah: event.jumlah,
      hargaSatuan: event.hargaSatuan,
      subtotal: subtotal,
    );

    final updatedNota = state.notaAktif
        .copyWith(items: items)
        .hitungUlang();

    emit(state.copyWith(
      status: NotaStatus.success,
      notaAktif: updatedNota,
      clearError: true,
    ));
  }

  void _onHapusItem(NotaHapusItemEvent event, Emitter<NotaState> emit) {
    final items = List<NotaItemEntity>.from(state.notaAktif.items);

    if (event.index < 0 || event.index >= items.length) {
      return;
    }

    items.removeAt(event.index);

    final updatedNota = state.notaAktif
        .copyWith(items: items)
        .hitungUlang();

    emit(state.copyWith(
      status: NotaStatus.success,
      notaAktif: updatedNota,
      clearError: true,
    ));
  }

  Future<void> _onSimpan(
    NotaSimpanEvent event,
    Emitter<NotaState> emit,
  ) async {
    if (state.notaAktif.items.isEmpty) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Tambahkan minimal satu item sebelum menyimpan.',
      ));
      return;
    }

    emit(state.copyWith(status: NotaStatus.loading, clearError: true));

    try {
      final notaUntukDisimpan = state.notaAktif.copyWith(
        tanggal: state.notaAktif.tanggal.isEmpty
            ? _tanggalSekarang()
            : state.notaAktif.tanggal,
        sudahDisimpan: true,
      );

      final savedId = await _dataSource.saveNota(notaUntukDisimpan);

      final notaTersimpan = notaUntukDisimpan.copyWith(id: savedId);

      final notaList = List<NotaEntity>.from(state.semuaNota);
      final existingIndex = notaList.indexWhere((n) => n.id == savedId);
      if (existingIndex >= 0) {
        notaList[existingIndex] = notaTersimpan;
      } else {
        notaList.insert(0, notaTersimpan);
      }

      emit(state.copyWith(
        status: NotaStatus.saved,
        notaAktif: notaTersimpan,
        semuaNota: notaList,
        pesanSukses: 'Nota berhasil disimpan!',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Gagal menyimpan nota: ${e.toString()}',
        clearSukses: true,
      ));
    }
  }

  Future<void> _onMuatSemua(
    NotaMuatSemuaEvent event,
    Emitter<NotaState> emit,
  ) async {
    emit(state.copyWith(status: NotaStatus.loading, clearError: true));

    try {
      final semuaNota = await _dataSource.fetchAllNota();
      emit(state.copyWith(
        status: NotaStatus.success,
        semuaNota: semuaNota,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Gagal memuat daftar nota: ${e.toString()}',
      ));
    }
  }

  void _onPilih(NotaPilihEvent event, Emitter<NotaState> emit) {
    emit(state.copyWith(
      status: NotaStatus.success,
      notaAktif: event.nota,
      clearError: true,
      clearSukses: true,
    ));
  }

  Future<void> _onHapus(
    NotaHapusEvent event,
    Emitter<NotaState> emit,
  ) async {
    emit(state.copyWith(status: NotaStatus.loading, clearError: true));

    try {
      await _dataSource.deleteNota(event.id);

      final notaList = state.semuaNota.where((n) => n.id != event.id).toList();

      NotaEntity notaAktif = state.notaAktif;
      if (state.notaAktif.id == event.id) {
        notaAktif = NotaEntity.kosong().copyWith(
          tanggal: _tanggalSekarang(),
        );
      }

      emit(state.copyWith(
        status: NotaStatus.success,
        semuaNota: notaList,
        notaAktif: notaAktif,
        pesanSukses: 'Nota berhasil dihapus.',
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NotaStatus.failure,
        pesanError: 'Gagal menghapus nota: ${e.toString()}',
      ));
    }
  }
}
