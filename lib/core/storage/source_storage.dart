import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class SourceStorage {
  Box? _box;

  Future<void> init() async {
    _box = await Hive.openBox(AppConstants.sourceBox);
  }

  String? getSourceUrl() {
    return _box?.get('source_url') as String?;
  }

  Future<void> saveSourceUrl(String url) async {
    await _box?.put('source_url', url);
  }

  List<String> getAllSources() {
    final list = _box?.get('sources') as List<dynamic>?;
    if (list == null) return [];
    return list.cast<String>();
  }

  Future<void> addSource(String url) async {
    final sources = getAllSources();
    if (!sources.contains(url)) {
      sources.add(url);
      await _box?.put('sources', sources);
    }
  }

  Future<void> removeSource(String url) async {
    final sources = getAllSources();
    sources.remove(url);
    await _box?.put('sources', sources);
  }
}
