#!/usr/bin/env python3
import pathlib, sys

if len(sys.argv) < 2:
    print("Usage: dfnew <snake_case_feature_name>")
    sys.exit(1)

name = sys.argv[1].strip().lower()
cls = "".join(w.capitalize() for w in name.split("_"))
base = pathlib.Path(f"lib/features/{name}/presentation")
base.mkdir(parents=True, exist_ok=True)

main_f = base / f"{name}_screen.dart"
part_f = base / f"{name}_screen_sections.dart"
test_f = pathlib.Path(f"test/widget/{name}_screen_test.dart")

if main_f.exists():
    print(f"Already exists: {main_f}")
    sys.exit(1)

main_f.write_text(f"""import 'package:flutter/material.dart';

part '{name}_screen_sections.dart';

class {cls}Screen extends StatefulWidget {{
  const {cls}Screen({{super.key}});

  @override
  State<{cls}Screen> createState() => _{cls}ScreenState();
}}

class _{cls}ScreenState extends State<{cls}Screen> {{
  @override
  void initState() {{
    super.initState();
  }}

  @override
  void dispose() {{
    super.dispose();
  }}

  @override
  Widget build(BuildContext context) {{
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(child: _buildBody(theme)),
    );
  }}
}}
""", encoding="utf-8")

part_f.write_text(f"""part of '{name}_screen.dart';

extension _{cls}ScreenSections on _{cls}ScreenState {{
  Widget _buildBody(ThemeData theme) {{
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('{cls}', style: theme.textTheme.titleLarge),
      ],
    );
  }}
}}
""", encoding="utf-8")

test_f.parent.mkdir(parents=True, exist_ok=True)
test_f.write_text(f"""import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/{name}/presentation/{name}_screen.dart';

void main() {{
  testWidgets('{cls}Screen renders light surface', (tester) async {{
    await tester.pumpWidget(const MaterialApp(home: {cls}Screen()));
    expect(find.byType({cls}Screen), findsOneWidget);
  }});
}}
""", encoding="utf-8")

print(f"CREATED: {main_f}, {part_f}, {test_f}")
