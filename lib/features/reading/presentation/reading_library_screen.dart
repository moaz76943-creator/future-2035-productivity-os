import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../../flashcards/domain/world_languages.dart';
import '../application/reading_providers.dart';
import '../data/reading_repository.dart';
import 'add_text_sheet.dart';

/// Saved texts with how far each has been read; tap to continue where you stopped.
class ReadingLibraryScreen extends ConsumerWidget {
  const ReadingLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final library = ref.watch(readingLibraryProvider);
    return ModuleScaffold(
      title: l10n.moduleReading,
      hue: ModuleHue.notes,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(showAddTextSheet(context)),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.readingAddText),
      ),
      slivers: [
        SliverAsyncValueView<List<ReadingSummary>>(
          value: library,
          onRetry: () => ref.invalidate(readingLibraryProvider),
          data: (items) {
            if (items.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: l10n.moduleReading,
                  message: l10n.readingEmpty,
                  hue: ModuleHue.notes,
                  actionLabel: l10n.readingAddText,
                  onAction: () => unawaited(showAddTextSheet(context)),
                ),
              );
            }
            return SliverList.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => _TextTile(item: items[i]),
            );
          },
        ),
      ],
    );
  }
}

class _TextTile extends ConsumerWidget {
  const _TextTile({required this.item});
  final ReadingSummary item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final lang = item.language.isEmpty ? '' : languageDisplayName(item.language);
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: Space.page),
        child: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error),
      ),
      confirmDismiss: (_) => confirmAction(
        context,
        title: l10n.readingDeleteText,
        message: l10n.trashDeleteBody,
        confirmLabel: l10n.actionDelete,
        destructive: true,
      ),
      onDismissed: (_) => unawaited(ref.read(readingRepositoryProvider).delete(item.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.page, vertical: 4),
        child: Material(
          color: context.lux.surface,
          borderRadius: BorderRadius.circular(Radii.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.lg),
            onTap: () => context.push(Routes.reader(item.id)),
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                      ),
                      if (item.source != 'paste')
                        Flexible(flex: 0, child: Text(item.source.toUpperCase(), style: context.text.labelSmall)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [if (lang.isNotEmpty) lang, fmt.percent(item.progress)].join(' · '),
                    style: context.text.bodySmall?.copyWith(color: context.lux.ink2),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: LinearProgressIndicator(value: item.progress, minHeight: 4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
