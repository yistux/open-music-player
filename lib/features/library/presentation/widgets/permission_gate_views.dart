import 'package:flutter/material.dart';

/// First-launch rationale, shown BEFORE the OS dialog is ever invoked —
/// per the `permissions` spec's "First launch, permission not yet
/// requested" scenario.
class PermissionRationaleView extends StatelessWidget {
  const PermissionRationaleView({required this.onGrant, super.key});

  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Access your music', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Open Music Player needs permission to read audio files on '
              'this device to build your library. No data ever leaves '
              'your device.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onGrant, child: const Text('Grant access')),
          ],
        ),
      ),
    );
  }
}

/// Denied-but-retryable state — distinct from the permanently-denied
/// state, per the `permissions` spec's "Permission Denied Flow"
/// requirement.
class PermissionDeniedRetryView extends StatelessWidget {
  const PermissionDeniedRetryView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.block_outlined,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text('Permission denied', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Audio access is required to show your library.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Permanently-denied state — per the `permissions` spec's "Permanently
/// Denied Flow" requirement, the OS dialog MUST NOT be re-invoked here;
/// the only path forward is the system settings screen.
class PermissionSettingsView extends StatelessWidget {
  const PermissionSettingsView({required this.onOpenSettings, super.key});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.settings_outlined,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text('Permission required', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Audio access was permanently denied. Enable it from app '
              'settings to continue.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onOpenSettings,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open settings'),
            ),
          ],
        ),
      ),
    );
  }
}
