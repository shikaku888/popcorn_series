import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:media_kit/media_kit.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/storage/source_storage.dart';
import 'features/series/presentation/bloc/series_bloc.dart';
import 'features/player/presentation/bloc/player_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await Hive.initFlutter();
  await initDependencies();
  final sourceStorage = sl<SourceStorage>();
  await sourceStorage.init();

  runApp(PopcornSeriesApp(sourceStorage: sourceStorage));
}

class PopcornSeriesApp extends StatelessWidget {
  final SourceStorage sourceStorage;

  const PopcornSeriesApp({super.key, required this.sourceStorage});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SeriesBloc>()),
        BlocProvider(create: (_) => sl<PlayerBloc>()),
      ],
      child: MaterialApp.router(
        title: 'Popcorn Series',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: createRouter(),
      ),
    );
  }
}
