import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../source/presentation/screens/add_source_screen.dart';
import '../bloc/series_bloc.dart';
import '../widgets/series_card.dart';

class HomeScreen extends StatefulWidget {
  final String? sourceUrl;
  const HomeScreen({super.key, this.sourceUrl});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.sourceUrl != null && widget.sourceUrl!.isNotEmpty) {
      context.read<SeriesBloc>().add(LoadSeries(widget.sourceUrl!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<SeriesBloc, SeriesState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 60,
                floating: true,
                title: Text(
                  state.feed?.title ?? 'Popcorn Series',
                  style: AppTextStyles.headlineLarge,
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline,
                        color: AppColors.primaryRose),
                    onPressed: () => _showAddSource(context),
                    tooltip: 'Thêm nguồn',
                  ),
                ],
              ),
              switch (state.status) {
                SeriesStatus.initial => _emptyState(),
                SeriesStatus.loading => _loadingState(),
                SeriesStatus.failure => _errorState(state.error),
                SeriesStatus.success => _seriesGrid(state),
              },
            ],
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.movie_creation_outlined,
                  size: 80, color: AppColors.textSecondary),
              const SizedBox(height: 16),
              Text(
                'Chưa có nguồn nào',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Thêm nguồn phim để bắt đầu xem',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildAddSourceButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingState() {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => const _SeriesCardShimmer(),
          childCount: 6,
        ),
      ),
    );
  }

  Widget _errorState(String? error) {
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: AppColors.errorRed),
              const SizedBox(height: 16),
              Text(
                'Không thể tải dữ liệu',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error ?? 'Vui lòng kiểm tra URL nguồn',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildAddSourceButton(),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () {
                  final url = widget.sourceUrl;
                  if (url != null && url.isNotEmpty) {
                    context.read<SeriesBloc>().add(RefreshSeries(url));
                  }
                },
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _seriesGrid(SeriesState state) {
    final seriesList = state.feed?.series ?? [];
    if (seriesList.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Text('Không có series nào',
              style: AppTextStyles.bodyLarge),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final series = seriesList[index];
            return Padding(
              padding: EdgeInsets.only(
                top: index.isEven ? 0 : 20,
              ),
              child: SeriesCard(
                series: series,
                onTap: () => _openSeriesDetail(context, series, state.feed?.title ?? ''),
              ),
            );
          },
          childCount: seriesList.length,
        ),
      ),
    );
  }

  void _showAddSource(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddSourceScreen()),
    );
  }

  void _openSeriesDetail(BuildContext context, series, String feedTitle) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _seriesDetailScreen(series, feedTitle),
      ),
    );
  }

  Widget _seriesDetailScreen(series, String feedTitle) {
    return Scaffold(
      appBar: AppBar(title: Text(series.title)),
      body: _EpisodeListScreen(series: series),
    );
  }

  Widget _buildAddSourceButton() {
    return FilledButton.icon(
      onPressed: () => _showAddSource(context),
      icon: const Icon(Icons.add),
      label: const Text('Thêm nguồn phim'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryRose,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _SeriesCardShimmer extends StatelessWidget {
  const _SeriesCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.shimmerBase,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.shimmerHighlight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              height: 12,
              width: 100,
              decoration: BoxDecoration(
                color: AppColors.shimmerHighlight,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeListScreen extends StatelessWidget {
  final dynamic series;
  const _EpisodeListScreen({required this.series});

  @override
  Widget build(BuildContext context) {
    final episodes = series.episodes as List<dynamic>;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: episodes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final ep = episodes[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.primaryRose.withValues(alpha: 0.2),
            child: Text(
              '${ep.num}',
              style: const TextStyle(color: AppColors.primaryRose),
            ),
          ),
          title: Text(ep.title, style: AppTextStyles.titleMedium),
          subtitle: ep.duration != null
              ? Text(ep.duration!, style: AppTextStyles.bodySmall)
              : null,
          trailing: const Icon(Icons.play_circle_fill,
              color: AppColors.primaryRose),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _buildPlayer(context, ep),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPlayer(BuildContext context, dynamic episode) {
    return Scaffold(
      appBar: AppBar(title: Text('${series.title} - Tập ${episode.num}')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_circle_fill,
                size: 80, color: AppColors.primaryRose),
            const SizedBox(height: 16),
            Text('Đang phát: ${episode.title}',
                style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text('URL: ${episode.url}', style: AppTextStyles.bodySmall),
            const SizedBox(height: 24),
            Text('Video player sẽ phát tại đây',
                style: AppTextStyles.bodyMedium),
          ],
        ),
      ),
    );
  }
}
