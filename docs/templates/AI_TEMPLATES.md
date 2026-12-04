# Ready-to-Copy Templates for AI Agents

Use these templates to match project architecture and pass all checks on the first try.

## 1. Light Futuristic Screen + `part` Split
Main file (`lib/features/<feature>/<name>_screen.dart`, keep under 350 lines):
```dart
import 'package:flutter/material.dart';

part '<name>_screen_sections.dart';

class SampleFeatureScreen extends StatefulWidget {
  const SampleFeatureScreen({super.key});

  @override
  State<SampleFeatureScreen> createState() => _SampleFeatureScreenState();
}

class _SampleFeatureScreenState extends State<SampleFeatureScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: _buildMainContent(theme),
      ),
    );
  }
}
```

Part file (`lib/features/<feature>/<name>_screen_sections.dart`):
```dart
part of '<name>_screen.dart';

extension _SampleFeatureScreenSections on _SampleFeatureScreenState {
  Widget _buildMainContent(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Calm Light Section', style: theme.textTheme.titleLarge),
      ],
    );
  }
}
```

## 2. Clean Test / Golden Helper Template
Always include `package:flutter/foundation.dart` whenever using `FlutterError` or foundation APIs:
```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders calm light screen without errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
```
