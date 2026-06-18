import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

sealed class PlayerEvent extends Equatable {
  const PlayerEvent();
  @override
  List<Object?> get props => [];
}

final class PlayVideo extends PlayerEvent {
  final String url;
  const PlayVideo(this.url);
  @override
  List<Object?> get props => [url];
}

final class PauseVideo extends PlayerEvent {
  const PauseVideo();
}

final class StopVideo extends PlayerEvent {
  const StopVideo();
}

enum PlayerStatus { idle, playing, paused, error }

final class PlayerState extends Equatable {
  final PlayerStatus status;
  final String? error;

  const PlayerState({this.status = PlayerStatus.idle, this.error});

  PlayerState copyWith({PlayerStatus? status, String? error}) {
    return PlayerState(
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, error];
}

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(const PlayerState()) {
    on<PlayVideo>((event, emit) {
      emit(state.copyWith(status: PlayerStatus.playing, error: null));
    });
    on<PauseVideo>((event, emit) {
      emit(state.copyWith(status: PlayerStatus.paused));
    });
    on<StopVideo>((event, emit) {
      emit(const PlayerState(status: PlayerStatus.idle));
    });
  }
}
