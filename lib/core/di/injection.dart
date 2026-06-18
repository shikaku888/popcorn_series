import 'package:get_it/get_it.dart';
import '../network/dio_client.dart';
import '../storage/source_storage.dart';
import '../../features/series/data/datasources/series_remote_datasource.dart';
import '../../features/series/data/repositories/series_repository_impl.dart';
import '../../features/series/domain/repositories/series_repository.dart';
import '../../features/series/domain/usecases/fetch_series_usecase.dart';
import '../../features/series/presentation/bloc/series_bloc.dart';
import '../../features/player/presentation/bloc/player_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<DioClient>(() => DioClient());
  sl.registerLazySingleton<SourceStorage>(() => SourceStorage());

  sl.registerLazySingleton<SeriesRemoteDataSource>(
      () => SeriesRemoteDataSource(sl<DioClient>()));
  sl.registerLazySingleton<SeriesRepository>(
      () => SeriesRepositoryImpl(sl<SeriesRemoteDataSource>()));
  sl.registerLazySingleton<FetchSeriesUseCase>(
      () => FetchSeriesUseCase(sl<SeriesRepository>()));

  sl.registerFactory<SeriesBloc>(
      () => SeriesBloc(fetchSeries: sl<FetchSeriesUseCase>()));
  sl.registerFactory<PlayerBloc>(() => PlayerBloc());
}
