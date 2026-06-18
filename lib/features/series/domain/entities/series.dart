import 'package:equatable/equatable.dart';

class Series extends Equatable {
  final String id;
  final String title;
  final String? cover;
  final String? description;
  final List<Episode> episodes;
  final int totalEpisodes;

  const Series({
    required this.id,
    required this.title,
    this.cover,
    this.description,
    required this.episodes,
    this.totalEpisodes = 0,
  });

  @override
  List<Object?> get props => [id, title, cover, description, totalEpisodes];
}

class Episode extends Equatable {
  final int num;
  final String title;
  final String url;
  final String? duration;

  const Episode({
    required this.num,
    required this.title,
    required this.url,
    this.duration,
  });

  @override
  List<Object?> get props => [num, title, url, duration];
}
