import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../batch_replace/widgets/diff_preview_widget.dart';
import 'josa_correction_provider.dart';
import 'widgets/josa_type_selector.dart';

class JosaCorrectionScreen extends ConsumerWidget {
  const JosaCorrectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(josaCorrectionProvider);
    final notifier = ref.read(josaCorrectionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Josa Correction'),
        actions: [
          if (state.hasCorrections)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.correctionCount} corrections',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Error message
          if (state.error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: Theme.of(context).colorScheme.errorContainer,
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: notifier.clearError,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

          // Josa type selector
          Expanded(
            flex: 2,
            child: JosaTypeSelector(
              selectedTypes: state.selectedTypes,
              onToggle: notifier.toggleJosaType,
              onSelectAll: notifier.selectAllTypes,
              onDeselectAll: notifier.deselectAllTypes,
            ),
          ),

          // Scan button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                Text(
                  '${state.selectedTypes.length} types selected',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: state.selectedTypes.isNotEmpty && !state.isScanning
                      ? notifier.scan
                      : null,
                  child: state.isScanning
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Scan'),
                ),
              ],
            ),
          ),

          // Preview panel
          Expanded(
            flex: 3,
            child: state.hasPreview
                ? Column(
                    children: [
                      // Correction summary
                      if (state.corrections.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          color: Theme.of(context)
                              .colorScheme
                              .secondaryContainer
                              .withValues(alpha: 0.5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Found ${state.corrections.length} josa usages, ${state.correctionCount} need correction',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),

                      // Diff preview
                      Expanded(
                        child: state.hasCorrections
                            ? DiffPreviewWidget(diff: state.diffResult!)
                            : const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: 64,
                                      color: Colors.green,
                                    ),
                                    SizedBox(height: 16),
                                    Text('All josa usages are correct!'),
                                  ],
                                ),
                              ),
                      ),

                      // Action buttons
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: notifier.clearPreview,
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                onPressed: state.hasCorrections
                                    ? () async {
                                        await notifier.applyCorrections();
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                        }
                                      }
                                    : null,
                                child: state.isApplying
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Apply'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.spellcheck,
                          size: 64,
                          color: Theme.of(context).disabledColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select josa types and click Scan',
                          style: TextStyle(
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Korean josa correction will automatically\nfix particle agreement errors',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
