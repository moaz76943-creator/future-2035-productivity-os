part of '../goal_editor_sheet.dart';

/// Log-progress sheet: amount and optional note. Returns true when saved.
Future<bool> showLogProgressSheet(BuildContext context, GoalRow goal) async {
  final r = await showAppSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _LogProgressSheet(goal: goal),
  );
  return r ?? false;
}

class _LogProgressSheet extends ConsumerStatefulWidget {
  const _LogProgressSheet({required this.goal});
  final GoalRow goal;
  @override
  ConsumerState<_LogProgressSheet> createState() => _LogProgressSheetState();
}

class _LogProgressSheetState extends ConsumerState<_LogProgressSheet> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController(text: '1');
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(goalsRepositoryProvider)
          .addEntry(widget.goal.id, parseGoalAmount(_amount.text)!, note: _note.text.trim());
      if (mounted) Navigator.pop(context, true);
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, context.l10n.errorSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unit = widget.goal.unit.trim();
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: Space.page,
        end: Space.page,
        bottom: sheetBottomInset(context) + Space.lg,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.actionLog, style: context.text.titleLarge),
            const SizedBox(height: Space.xxs),
            Text(
              widget.goal.title,
              style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: Space.md),
            TextFormField(
              key: const ValueKey('log-amount'),
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.goalLogAmount,
                suffixText: unit.isEmpty ? null : unit,
              ),
              validator: (v) {
                final n = parseGoalAmount(v ?? '');
                return (n == null || n <= 0) ? l10n.validationPositiveNumber : null;
              },
            ),
            const SizedBox(height: Space.md),
            TextFormField(
              key: const ValueKey('log-note'),
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(labelText: l10n.goalLogNote),
            ),
            const SizedBox(height: Space.lg),
            FilledButton(
              key: const ValueKey('log-save'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.actionSave),
            ),
          ],
        ),
      ),
    );
  }
}
