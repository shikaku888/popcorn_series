import '../../domain/entities/series_feed.dart';
import 'series_model.dart';

class SeriesFeedModel {
  final String title;
  final int version;
  final List<SeriesModel> series;

  const SeriesFeedModel({
    required this.title,
    this.version = 1,
    required this.series,
  });

  factory SeriesFeedModel.fromJson(Map<String, dynamic> json) {
    return SeriesFeedModel(
      title: json['title'] as String? ?? 'Series',
      version: json['version'] as int? ?? 1,
      series: (json['series'] as List<dynamic>)
          .map((e) => SeriesModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  SeriesFeed toEntity() {
    return SeriesFeed(
      title: title,
      version: version,
      series: series.map((s) => s.toEntity()).toList(),
    );
  }
}
