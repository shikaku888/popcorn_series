import '../../../../core/error/guard.dart';
import '../../../../core/types/either.dart';
import '../../domain/entities/series_feed.dart';
import '../../domain/repositories/series_repository.dart';
import '../datasources/series_remote_datasource.dart';

class SeriesRepositoryImpl implements SeriesRepository {
  final SeriesRemoteDataSource _remoteDataSource;

  SeriesRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, SeriesFeed>> fetchSeries(String sourceUrl) {
    return guard(() async {
      final model = await _remoteDataSource.fetchSeries(sourceUrl);
      return model.toEntity();
    });
  }
}
