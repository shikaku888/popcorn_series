import '../../../../core/error/failures.dart';
import '../../../../core/types/either.dart';
import '../entities/series_feed.dart';

abstract class SeriesRepository {
  Future<Either<Failure, SeriesFeed>> fetchSeries(String sourceUrl);
}
