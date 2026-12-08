import 'package:flutter/material.dart';

/// Gate shown while `MANAGE_EXTERNAL_STORAGE` is not yet granted.
///
/// Unlike the `library` feature's permission gate views, there is only
/// one state here (no rationale/denied/permanently-denied split) — this
/// permission is granted through a dedicated Settings screen, not an OS
/// dialog, so there is nothing to retry differently.
class StorageAccessGateView extends StatelessWidget {
  const StorageAccessGateView({required this.onGrant, super.key});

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
              Icons.folder_open_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Browse files', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'The file explorer needs "Access to all files" to browse '
              'the real filesystem as a fallback when the regular scan '
              'does not find your songs.',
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
