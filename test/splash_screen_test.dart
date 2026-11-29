import 'dart:async';

import 'package:chowka_bara/main.dart';
import 'package:chowka_bara/services/table_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SlowStore extends TableStore {
  final ready = Completer<void>();
  int loads = 0;

  @override
  Future<void> load() {
    loads++;
    return ready.future;
  }
}

void main() {
  testWidgets('reduced motion during loading still waits for local data', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({});
    final store = _SlowStore();
    await tester.pumpWidget(ChowkaBaraApp(store: store));
    await tester.pump(const Duration(milliseconds: 150));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Opening the game room'), findsOneWidget);
    expect(store.loads, 1);
    store.ready.complete();
    await tester.pumpAndSettle();
    expect(find.text('Play game'), findsOneWidget);
    expect(find.text('Opening the game room'), findsNothing);
  });
}
