import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_error_widget.dart';
import '../../../../shared/widgets/app_loading_widget.dart';
import '../providers/player_providers.dart';
import '../widgets/player_controls.dart';

class PlayerPage extends ConsumerWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(playerStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Now Playing')),
      body: stateAsync.when(
        data: (state) => PlayerControls(state: state),
        loading: () => const AppLoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(message: error.toString()),
      ),
    );
  }
}
