// lib/di/injection_container.dart

import 'package:get_it/get_it.dart';

import '../core/services/pdf_generator_service.dart';
import '../features/nota_calculator/data/datasources/nota_local_data_source.dart';
import '../features/nota_calculator/presentation/bloc/nota_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // ─── Services ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PdfGeneratorService>(
    () => PdfGeneratorService(),
  );

  // ─── Data Sources ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<NotaLocalDataSource>(
    () => NotaLocalDataSourceImpl(),
  );

  // ─── Initialize Database ───────────────────────────────────────────────────
  // Inisialisasi database secara eksplisit agar tabel sudah siap
  // sebelum aplikasi mulai berjalan.
  await sl<NotaLocalDataSource>().initDatabase();

  // ─── BLoC / State Management ───────────────────────────────────────────────
  // Bloc didaftarkan sebagai Factory agar setiap halaman mendapat instance baru,
  // namun berbagi DataSource yang sama (singleton).
  sl.registerFactory<NotaBloc>(
    () => NotaBloc(
      dataSource: sl<NotaLocalDataSource>(),
    ),
  );
}
