import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/series_feed_model.dart';

class SeriesRemoteDataSource {
  final DioClient _client;

  SeriesRemoteDataSource(this._client);

  Future<SeriesFeedModel> fetchSeries(String url) async {
    final response = await _client.get(url);
    return SeriesFeedModel.fromJson(response.data as Map<String, dynamic>);
  }
}
