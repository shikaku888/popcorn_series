import 'package:equatable/equatable.dart';
import 'series.dart';

class SeriesFeed extends Equatable {
  final String title;
  final int version;
  final List<Series> series;

  const SeriesFeed({
    required this.title,
    this.version = 1,
    required this.series,
  });

  @override
  List<Object?> get props => [title, version, series];
}
