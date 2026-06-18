import '../../domain/entities/series.dart';

class SeriesModel {
  final String id;
  final String title;
  final String? cover;
  final String? description;
  final List<EpisodeModel> episodes;

  const SeriesModel({
    required this.id,
    required this.title,
    this.cover,
    this.description,
    required this.episodes,
  });

  factory SeriesModel.fromJson(Map<String, dynamic> json) {
    return SeriesModel(
      id: json['id'] as String,
      title: json['title'] as String,
      cover: json['cover'] as String?,
      description: json['description'] as String?,
      episodes: (json['episodes'] as List<dynamic>)
          .map((e) => EpisodeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'cover': cover,
      'description': description,
      'episodes': episodes.map((e) => e.toJson()).toList(),
    };
  }

  Series toEntity() {
    return Series(
      id: id,
      title: title,
      cover: cover,
      description: description,
      episodes: episodes.map((e) => e.toEntity()).toList(),
      totalEpisodes: episodes.length,
    );
  }
}

class EpisodeModel {
  final int num;
  final String title;
  final String url;
  final String? duration;

  const EpisodeModel({
    required this.num,
    required this.title,
    required this.url,
    this.duration,
  });

  factory EpisodeModel.fromJson(Map<String, dynamic> json) {
    return EpisodeModel(
      num: json['num'] as int,
      title: json['title'] as String,
      url: json['url'] as String,
      duration: json['duration'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'num': num,
      'title': title,
      'url': url,
      'duration': duration,
    };
  }

  Episode toEntity() {
    return Episode(
      num: num,
      title: title,
      url: url,
      duration: duration,
    );
  }
}
