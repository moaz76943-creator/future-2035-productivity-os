part of '../note_editor_screen.dart';

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> with WidgetsBindingObserver {
  late final NotesRepository _repo;
  late final NoteImagesRepository _images;
  final _title = TextEditingController();
  final _body = NoteEditingController();
  final _bodyFocus = FocusNode();

  bool _loaded = false;
  bool _missing = false;
  bool _preview = false;
  bool _deleted = false;
  NoteSaveStatus _status = NoteSaveStatus.saved;
  String _savedTitle = '';
  String _savedBody = '';
  DateTime? _savedAt;
  Timer? _debounce;
  bool _inFlight = false;
  bool _pending = false;

  bool get _dirty => _title.text != _savedTitle || _body.text != _savedBody;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(notesRepositoryProvider);
    _images = ref.read(noteImagesRepositoryProvider);
    _body
      ..onToggleCheckbox = _toggleCheckbox
      ..onImageOptions = _imageOptions
      ..accent = ModuleHue.notes.b;
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    NoteRow? note;
    try {
      note = await _repo.byId(widget.noteId);
    } catch (_) {
      note = null;
    }
    if (!mounted) return;
    setState(() {
      _loaded = true;
      if (note == null || note.deletedAt != null) {
        _missing = true;
        return;
      }
      _savedTitle = note.title;
      _savedBody = note.body;
      _savedAt = note.updatedAt;
      _title.text = note.title;
      // Leftovers of empty formatting are dropped (saved with the next edit).
      _body.text = NoteText.removeEmptyMarkers(note.body);
    });
    _title.addListener(_onChanged);
    _body.addListener(_onChanged);
  }

  void _onChanged() {
    if (!_dirty) {
      if (_status == NoteSaveStatus.unsaved) setState(() => _status = NoteSaveStatus.saved);
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(NoteEditorScreen.autosaveDelay, _flush);
    if (_status != NoteSaveStatus.unsaved && !_inFlight) {
      setState(() => _status = NoteSaveStatus.unsaved);
    }
  }

  /// Persists the current text if it differs from what was last saved.
  /// Saves are serialized; edits made during a save are saved afterwards.
  Future<void> _flush() async {
    _debounce?.cancel();
    if (!_loaded || _missing || _deleted || !_dirty) return;
    if (_inFlight) {
      _pending = true;
      return;
    }
    _inFlight = true;
    final title = _title.text;
    final body = _body.text;
    if (mounted) setState(() => _status = NoteSaveStatus.saving);
    try {
      final at = await _repo.save(widget.noteId, title: title, body: body);
      _savedTitle = title;
      _savedBody = body;
      _savedAt = at;
      if (mounted) {
        setState(() => _status = _dirty ? NoteSaveStatus.unsaved : NoteSaveStatus.saved);
      }
    } catch (_) {
      if (mounted) setState(() => _status = NoteSaveStatus.failed);
      _pending = false;
    } finally {
      _inFlight = false;
    }
    if (_pending || (_dirty && _status != NoteSaveStatus.failed)) {
      _pending = false;
      await _flush();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _flush();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    if (_loaded && !_missing && !_deleted) {
      final title = _title.text;
      final body = _body.text;
      if (title.trim().isEmpty &&
          body.trim().isEmpty &&
          _savedTitle.trim().isEmpty &&
          _savedBody.trim().isEmpty) {
        // An untouched blank note leaves nothing behind.
        _repo.purge(widget.noteId).catchError((_) {});
      } else {
        // Pictures removed from the text are deleted when the note closes
        // (not while editing, so undo can still bring them back).
        final id = widget.noteId;
        (_dirty ? _repo.save(id, title: title, body: body) : Future.value(DateTime(0)))
            .then((_) => _images.removeUnused(id, body))
            .catchError((_) => 0);
      }
    }
    _title.dispose();
    _body.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- actions

  void _apply(TextEditingValue Function(TextEditingValue) transform) {
    _body.value = transform(_body.value);
    _bodyFocus.requestFocus();
  }

  void _toggleCheckbox(int line) {
    final next = NoteText.toggleCheckbox(_body.text, line);
    if (next == _body.text) return;
    // Same length: the cursor stays where it was.
    _body.value = _body.value.copyWith(text: next);
    _flush();
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: LoadingState(label: l10n.stateLoading),
      );
    }
    if (_missing) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.note_alt_outlined,
          title: l10n.notesNotFound,
          message: l10n.notesEmptyMessage,
          hue: ModuleHue.notes,
        ),
      );
    }
    final note = ref.watch(noteByIdProvider(widget.noteId)).value;
    final hue = ModuleHue.notes;
    final lux = context.lux;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: _preview ? l10n.notesWrite : l10n.actionPreview,
            isSelected: _preview,
            icon: Icon(_preview ? Icons.edit_rounded : Icons.visibility_outlined),
            onPressed: () {
              setState(() => _preview = !_preview);
              if (_preview) {
                FocusScope.of(context).unfocus();
                _flush();
              }
            },
          ),
          if (note != null) ...[
            IconButton(
              tooltip: note.pinned ? l10n.actionUnpin : l10n.actionPin,
              icon: Icon(
                note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                color: note.pinned ? hue.a : null,
              ),
              onPressed: () => _repo.setFlags(note.id, pinned: !note.pinned),
            ),
            IconButton(
              tooltip: note.favorite ? l10n.noteUnfavorite : l10n.noteFavorite,
              icon: Icon(
                note.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: note.favorite ? Palette.champagne : null,
              ),
              onPressed: () => _repo.setFlags(note.id, favorite: !note.favorite),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.actionMore,
              onSelected: (v) async {
                switch (v) {
                  case 'archive':
                    final archive = !note.archived;
                    await _repo.setFlags(note.id, archived: archive);
                    if (context.mounted) {
                      showUndoSnack(
                        context,
                        archive ? l10n.notesArchivedSnack : l10n.notesUnarchivedSnack,
                        onUndo: () => _repo.setFlags(note.id, archived: !archive),
                      );
                    }
                  case 'connections':
                    await _showConnections(note.title);
                  case 'move':
                    await _moveNotebook(note);
                  case 'project':
                    await _linkProject(note);
                  case 'share':
                    await shareNotes(context, '${_title.text}\n\n${_body.text}');
                  case 'file':
                    await _flush(); // the file holds what is on screen
                    if (context.mounted) await showNoteTransferById(context, ref, note.id);
                  case 'delete':
                    await _delete();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'archive',
                  child: Text(note.archived ? l10n.actionUnarchive : l10n.actionArchive),
                ),
                PopupMenuItem(
                  key: const Key('noteConnections'),
                  value: 'connections',
                  child: Text(l10n.noteConnections),
                ),
                PopupMenuItem(value: 'move', child: Text(l10n.noteMoveTo)),
                PopupMenuItem(
                  key: const Key('noteProjectItem'),
                  value: 'project',
                  child: Text(l10n.noteLinkProject),
                ),
                PopupMenuItem(value: 'share', child: Text(l10n.actionShare)),
                PopupMenuItem(value: 'file', child: Text(l10n.transferTitle)),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.actionDelete, style: TextStyle(color: lux.danger)),
                ),
              ],
            ),
          ],
          const SizedBox(width: Space.xxs),
        ],
      ),
      body: Column(
        children: [
          // Formatting stays pinned right under the app bar, never lost below the keyboard.
          if (!_preview) _FormatToolbar(onApply: _apply, body: _body, onImage: _addImage),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xxxl),
              children: [
                _DirectionalField(
                  controller: _title,
                  builder: (dir) => TextField(
                    key: const ValueKey('note-title'),
                    controller: _title,
                    textDirection: dir,
                    maxLines: null,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _bodyFocus.requestFocus(),
                    style: context.text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: lux.ink,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.noteTitleHint,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: Space.xs),
                    ),
                  ),
                ),
                _MetaRow(
                  status: _status,
                  savedAt: _savedAt,
                  body: _body,
                  note: note,
                  onRetry: _flush,
                  onNotebook: note == null ? null : () => _moveNotebook(note),
                ),
                if (!_preview) NoteTemplatesRow(title: _title, body: _body),
                const SizedBox(height: Space.sm),
                if (_preview)
                  ValueListenableBuilder(
                    valueListenable: _body,
                    builder: (_, v, _) => MarkdownPreview(
                      body: v.text,
                      accent: hue.a,
                      onToggleCheckbox: _toggleCheckbox,
                      onOpenLink: _openLink,
                    ),
                  )
                else
                  _DirectionalField(
                    controller: _body,
                    builder: (dir) => Semantics(
                      // The mic button splits the field's semantics; name it once for screen readers.
                      label: l10n.noteBodyHint,
                      child: TextField(
                        key: const ValueKey('note-body'),
                        controller: _body,
                        focusNode: _bodyFocus,
                        textDirection: dir,
                        minLines: 10,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        inputFormatters: const [NoteListFormatter()],
                        textCapitalization: TextCapitalization.sentences,
                        style: context.text.bodyLarge?.copyWith(height: 1.55, color: lux.ink),
                        decoration: InputDecoration(
                          hintText: l10n.noteBodyHint,
                          hintMaxLines: 3,
                          suffixIcon: MicButton(controller: _body),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ),
                // Tags, backlinks and linked tasks live in the ⋮ menu: the page is for writing.
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConnections(String title) => showAppSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(Space.page, 0, Space.page, sheetBottomInset(context) + Space.lg),
      children: [
        Text(context.l10n.noteConnections, style: context.text.titleLarge),
        _TagsSection(noteId: widget.noteId),
        _BacklinksSection(noteId: widget.noteId, title: title),
        _LinkedTasksSection(noteId: widget.noteId, onLink: _linkTask),
      ],
    ),
  );
}
