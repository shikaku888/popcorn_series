import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/series_feed.dart';
import '../../domain/usecases/fetch_series_usecase.dart';

sealed class SeriesEvent extends Equatable {
  const SeriesEvent();
  @override
  List<Object?> get props => [];
}

final class LoadSeries extends SeriesEvent {
  final String sourceUrl;
  const LoadSeries(this.sourceUrl);
  @override
  List<Object?> get props => [sourceUrl];
}

final class RefreshSeries extends SeriesEvent {
  final String sourceUrl;
  const RefreshSeries(this.sourceUrl);
  @override
  List<Object?> get props => [sourceUrl];
}

enum SeriesStatus { initial, loading, success, failure }

final class SeriesState extends Equatable {
  final SeriesStatus status;
  final SeriesFeed? feed;
  final String? error;

  const SeriesState({
    this.status = SeriesStatus.initial,
    this.feed,
    this.error,
  });

  SeriesState copyWith({
    SeriesStatus? status,
    SeriesFeed? feed,
    String? error,
  }) {
    return SeriesState(
      status: status ?? this.status,
      feed: feed ?? this.feed,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, feed, error];
}

class SeriesBloc extends Bloc<SeriesEvent, SeriesState> {
  final FetchSeriesUseCase _fetchSeries;

  SeriesBloc({required FetchSeriesUseCase fetchSeries})
      : _fetchSeries = fetchSeries,
        super(const SeriesState()) {
    on<LoadSeries>(_onLoadSeries);
    on<RefreshSeries>(_onRefreshSeries);
  }

  Future<void> _onLoadSeries(LoadSeries event, Emitter<SeriesState> emit) async {
    emit(state.copyWith(status: SeriesStatus.loading));

    final result = await _fetchSeries(event.sourceUrl);
    result.fold(
      (failure) => emit(state.copyWith(
        status: SeriesStatus.failure,
        error: failure.message,
      )),
      (feed) => emit(state.copyWith(
        status: SeriesStatus.success,
        feed: feed,
        error: null,
      )),
    );
  }

  Future<void> _onRefreshSeries(
      RefreshSeries event, Emitter<SeriesState> emit) async {
    final result = await _fetchSeries(event.sourceUrl);
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (feed) => emit(state.copyWith(
        status: SeriesStatus.success,
        feed: feed,
        error: null,
      )),
    );
  }
}
