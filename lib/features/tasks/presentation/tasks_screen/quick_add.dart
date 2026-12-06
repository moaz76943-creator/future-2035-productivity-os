part of '../tasks_screen.dart';

/// Pearl-glass quick-add bar: pencil, the field, a thin rule and the turquoise + button.
class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd({required this.tab, this.projectId});
  final TasksTab tab;
  final String? projectId;
  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _c = TextEditingController();
  final _focus = FocusNode();
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _c.text.trim();
    // Empty input: the + button (or the keyboard action) just focuses the field.
    // _busy blocks a second task from a double tap while the first one saves.
    if (title.isEmpty) {
      _focus.requestFocus();
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _create(title);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create(String title) async {
    final now = ref.read(clockProvider).now();
    final due = _dueForTab(widget.tab, now);
    await ref
        .read(tasksRepositoryProvider)
        .create(TaskDraft(title: title, dueAt: due, projectId: widget.projectId));
    _c.clear();
    _focus.requestFocus();
    if (mounted) showMessage(context, context.l10n.taskCreated);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tab == TasksTab.completed || widget.tab == TasksTab.archived) {
      return const SizedBox(height: Space.xs);
    }
    final l10n = context.l10n;
    final text = context.text;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.page, Space.xs, Space.page, Space.sm),
      // The whole bar focuses the field: the text itself is only one line tall.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Pointer-only helper: the text field inside carries the semantics.
        excludeFromSemantics: true,
        onTap: _focus.requestFocus,
        child: DecoratedBox(
          decoration: _glassDecoration(radius: 30),
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Space.md, 0, Space.xs, 0),
              child: Row(
                children: [
                  const Icon(Icons.edit_note_rounded, size: 26, color: _titleInk),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: TextField(
                      controller: _c,
                      focusNode: _focus,
                      textInputAction: TextInputAction.done,
                      maxLength: 500,
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                          null,
                      style: text.bodyLarge?.copyWith(color: _bodyInk),
                      cursorColor: _tealBottom,
                      // Borderless: the glass bar is the frame (the theme's field border would show).
                      decoration: InputDecoration(
                        isCollapsed: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: l10n.tasksQuickAddHint,
                        hintStyle: text.bodyLarge?.copyWith(
                          color: _bodyInk.withValues(alpha: 0.55),
                        ),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  // Fine vertical rule between the field and the + button.
                  SizedBox(
                    width: 1.2,
                    height: 28,
                    child: ColoredBox(color: _tealBottom.withValues(alpha: 0.3)),
                  ),
                  const SizedBox(width: Space.xs),
                  Tooltip(
                    message: l10n.actionAdd,
                    child: Semantics(
                      button: true,
                      label: l10n.actionAdd,
                      excludeSemantics: true,
                      onTap: _submit,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _submit,
                        child: SizedBox.square(
                          dimension: 48,
                          child: Center(
                            child: Opacity(
                              opacity: _busy ? 0.6 : 1,
                              child: DecoratedBox(
                                decoration: _tealDecoration(radius: 16),
                                child: const SizedBox.square(
                                  dimension: 44,
                                  child: Icon(Icons.add_rounded, size: 28, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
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
