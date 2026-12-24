import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_familia/constants.dart';
import 'package:lista_familia/database/app_database.dart';
import 'package:lista_familia/repositories/local_product_repository.dart';
import 'package:lista_familia/repositories/product_repository_impl.dart';
import 'package:lista_familia/screens/list_selector_screen.dart';
import 'package:lista_familia/services/sync_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LocalProductRepository local;
  late SyncService syncService;
  late ProductRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = LocalProductRepository(db);
    syncService = SyncService(db);
    repository = ProductRepositoryImpl(local, syncService);
  });

  tearDown(() async {
    syncService.dispose();
    await db.close();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ListSelectorScreen(repository: repository),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  group('ListSelectorScreen', () {
    testWidgets('shows check updates option in app bar menu', (tester) async {
      await local.addList('Supermercado', '🛒');

      await pumpScreen(tester);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Buscar actualizaciones'), findsOneWidget);

      await unmount(tester);
    });

    testWidgets('leaves room below last list for FAB and system navigation bar', (tester) async {
      await local.addList('Supermercado', '🛒');

      const bottomInset = 34.0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              padding: EdgeInsets.only(bottom: bottomInset),
            ),
            child: ListSelectorScreen(repository: repository),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final listView = tester.widget<ListView>(find.byType(ListView));
      final padding = listView.padding! as EdgeInsets;
      expect(padding.bottom, bottomInset + AppConstraints.listBottomClearance);

      await unmount(tester);
    });
  });
}
