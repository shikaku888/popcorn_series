import '../../../../core/error/failures.dart';
import '../../../../core/types/either.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/series_feed.dart';
import '../repositories/series_repository.dart';

class FetchSeriesUseCase extends UseCase<SeriesFeed, String> {
  final SeriesRepository _repository;

  FetchSeriesUseCase(this._repository);

  @override
  Future<Either<Failure, SeriesFeed>> call(String sourceUrl) {
    return _repository.fetchSeries(sourceUrl);
  }
}
