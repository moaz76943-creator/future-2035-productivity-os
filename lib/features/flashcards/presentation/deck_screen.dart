import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../../shared/share_text.dart';
import '../../engagement/presentation/engagement_share.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/indicators.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/deep_focus_visuals.dart';
import '../../../core/transfer/transfer_model.dart';
import '../../../core/transfer/transfer_service.dart';
import '../../../shared/widgets/transfer_sheet.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../../backup/application/backup_ui.dart';
import '../../../core/speech/tts_service.dart';
import '../../settings/application/settings_providers.dart';
import '../application/deck_view_prefs.dart';
import '../application/section_edits_provider.dart';
import '../application/section_names.dart';
import '../application/section_prefs.dart';
import '../application/flashcards_providers.dart';
import '../application/listen_controller.dart';
import '../domain/card_game.dart' show GameKind;
import '../domain/card_levels.dart';
import 'game_meta.dart';
import '../domain/speech_language.dart';
import '../domain/world_languages.dart';
import '../sections/section_assign.dart';
import '../sections/section_edits.dart';
import '../sections/section_tree.dart';
import '../sections/taxonomy.dart';
import 'review_screen.dart';
import 'widgets/card_table.dart';
import 'widgets/section_card.dart';
import 'widgets/section_tile.dart';
import 'widgets/sections_reorder_sheet.dart';
import 'widgets/section_word_map.dart';
import 'widgets/exam_line.dart';
import 'widgets/language_picker.dart' show languageLabelOf, pickLanguage;
import 'widgets/listen_bar.dart';
import '../domain/card_import.dart';
import '../domain/study.dart';
import 'study_sheets.dart';
import '../data/card_file_import.dart';
import '../data/anki_package.dart';
import '../data/cards_transfer.dart';
import '../data/learned_cards_export.dart';
import '../domain/card_extras.dart';
import '../domain/card_field_labels.dart';
import '../domain/learned_export.dart';
import '../data/flashcards_repository.dart';
import 'widgets/card_form_sheet.dart';
import '../domain/conjugation/conjugation.dart' show conjugationRulesFor;
import 'widgets/conjugation_sheet.dart';
import 'widgets/deck_form_sheet.dart';
import 'widgets/deck_language_pair.dart';
import '../../../core/design_system/components/app_sheet.dart';

part 'deck_screen/deck_screen_state.dart';
part 'deck_screen/deck_header.dart';
part 'deck_screen/import_dialog_state.dart';
part 'deck_screen/deck_actions.dart';
part 'deck_screen/deck_reorder.dart';
part 'deck_screen/deck_cards.dart';
part 'deck_screen/deck_menu.dart';
part 'deck_screen/sections_view.dart';
part 'deck_screen/sections_actions.dart';

const _hue = ModuleHue.flashcards;

enum _DeckMenu {
  paste,
  importFile,
  exportJson,
  exportCsv,
  edit,
  pair,
  stats,
  statsTop,
  layout,
  speech,
  reorder,
  delete,
}

/// Card list filters.
enum _CardFilter { all, newCards, due, hard, favorites, suspended }

enum _CardAction { favorite, duplicate, move, suspend, conjugate }

class DeckScreen extends ConsumerStatefulWidget {
  const DeckScreen({super.key, required this.deckId});
  final String deckId;

  @override
  ConsumerState<DeckScreen> createState() => _DeckScreenState();
}
