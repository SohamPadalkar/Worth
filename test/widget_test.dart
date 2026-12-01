import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';

import 'package:material_ui/material_ui.dart';

import 'package:worth/app/app.dart';
import 'package:worth/core/database/app_database.dart';
import 'package:worth/core/database/database_provider.dart';
import 'package:worth/features/settings/settings_provider.dart';

void main() {
  testWidgets('Worth launches successfully', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final preferences = await SharedPreferences.getInstance();

    final database = AppDatabase(NativeDatabase.memory());

    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(database),
        ],
        child: const WorthApp(),
      ),
    );

    await tester.pump();

    expect(find.byType(WorthApp), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
