// `material.dart` re-exports its own `RepeatMode` (from
// `repeating_animation_builder.dart`), which collides by name with the
// domain entity of the same name used throughout this widget — hidden
// here since this widget never needs the animation-builder version.
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/player_state.dart';
import '../../domain/entities/player_status.dart';
import '../../domain/entities/repeat_mode.dart';
import '../providers/player_providers.dart';

/// Thin playback-controls widget: current song info, seek bar,
/// play/pause/next/previous, shuffle/repeat toggles. Mirrors exactly the
/// same `PlayerRepository` calls the notification/lockscreen controls use
/// (per the `background-playback` spec's "Notification Controls"
/// requirement — one engine, every surface stays in sync).
class PlayerControls extends ConsumerWidget {
  const PlayerControls({required this.state, super.key});

  final PlayerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = state.currentSong;
    final theme = Theme.of(context);

    if (song == null) {
      return const Center(child: Text('Nothing is playing.'));
    }

    final duration = state.duration ?? Duration.zero;
    final position = state.position > duration ? duration : state.position;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.album, size: 128, color: theme.colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            song.title,
            style: theme.textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            song.artist,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Slider(
            value: position.inMilliseconds.toDouble(),
            max: duration.inMilliseconds == 0
                ? 1
                : duration.inMilliseconds.toDouble(),
            onChanged: (value) => ref.read(seekUseCaseProvider)(
              Duration(milliseconds: value.round()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(position),
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  _formatDuration(duration),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  Icons.shuffle,
                  color: state.shuffleEnabled
                      ? theme.colorScheme.primary
                      : null,
                ),
                tooltip: state.shuffleEnabled ? 'Shuffle: on' : 'Shuffle: off',
                onPressed: () =>
                    ref.read(setShuffleUseCaseProvider)(!state.shuffleEnabled),
              ),
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: () => ref.read(previousUseCaseProvider)(),
              ),
              IconButton.filled(
                iconSize: 40,
                icon: Icon(
                  state.status == PlayerStatus.playing
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
                onPressed: () => state.status == PlayerStatus.playing
                    ? ref.read(pauseUseCaseProvider)()
                    : ref.read(playUseCaseProvider)(),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: () => ref.read(nextUseCaseProvider)(),
              ),
              IconButton(
                icon: Icon(_repeatIcon(state.repeatMode)),
                color: state.repeatMode == RepeatMode.off
                    ? null
                    : theme.colorScheme.primary,
                tooltip: _repeatTooltip(state.repeatMode),
                onPressed: () => ref.read(setRepeatModeUseCaseProvider)(
                  _nextRepeatMode(state.repeatMode),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  IconData _repeatIcon(RepeatMode mode) =>
      mode == RepeatMode.one ? Icons.repeat_one : Icons.repeat;

  String _repeatTooltip(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
        return 'Repeat: off';
      case RepeatMode.all:
        return 'Repeat: all';
      case RepeatMode.one:
        return 'Repeat: one';
    }
  }

  RepeatMode _nextRepeatMode(RepeatMode current) {
    switch (current) {
      case RepeatMode.off:
        return RepeatMode.all;
      case RepeatMode.all:
        return RepeatMode.one;
      case RepeatMode.one:
        return RepeatMode.off;
    }
  }
}
