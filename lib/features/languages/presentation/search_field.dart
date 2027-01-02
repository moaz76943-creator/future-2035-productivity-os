import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/tokens.dart';

/// The section search box, shared by words and every other section.
///
/// A mistyped query used to be a trap: no clear button, and the empty
/// result was bare text, so getting the full list back meant deleting
/// every character by hand. The clear button appears only while there
/// is something to clear, and clearing never touches the level or topic
/// chips lit beside it.
class SectionSearchField extends StatelessWidget {
  const SectionSearchField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.hint,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: hasQuery
            ? IconButton(
                key: const Key('learnSearchClear'),
                tooltip: context.l10n.actionClear,
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
      onChanged: onChanged,
    );
  }
}

/// "No results" with its one-tap exit back to the full list.
class SearchNoResults extends StatelessWidget {
  const SearchNoResults({super.key, required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Flexible(child: Text(l10n.learnNoResults)),
        const SizedBox(width: Space.sm),
        TextButton.icon(
          key: const Key('learnSearchClearEmpty'),
          onPressed: onClear,
          icon: const Icon(Icons.close_rounded),
          label: Text(l10n.actionClear),
        ),
      ],
    );
  }
}
