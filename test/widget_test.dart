import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kot_tok/app/app.dart';
import 'package:kot_tok/features/Navigation/provider/bottom_app_bar_provider.dart';
import 'package:kot_tok/features/Navigation/screen/main_navigation_screen.dart';
import 'package:kot_tok/features/Navigation/widgets/search_app_bar.dart';
import 'package:kot_tok/features/auth/screens/sign_in_screen.dart';
import 'package:kot_tok/features/home/models/note_model.dart';
import 'package:kot_tok/features/home/providers/category_provider.dart';
import 'package:kot_tok/features/home/providers/home_provider.dart';
import 'package:kot_tok/features/home/providers/note_editor_provider.dart';
import 'package:kot_tok/features/home/screens/home_screen.dart';
import 'package:kot_tok/features/home/screens/note_editor_screen.dart';
import 'package:kot_tok/features/home/widgets/summary_stats_card.dart';
import 'package:kot_tok/features/splash/screen/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://hdvwaehfgrclnpxdlkyy.supabase.co',
      publishableKey: 'sb_publishable_w4Sf74zyDLcNh0ERUqdoeQ_JHINX269',
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.instance.client.auth.signOut();
  });

  testWidgets('App smoke test - starts on SplashScreen and navigates to SignInScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.byType(SplashScreen), findsOneWidget);

    // Advance timer past splash delay
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('MainNavigationScreen smoke test - renders SearchAppBar and toggles grid/single column icon', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
          ChangeNotifierProvider(create: (_) => HomeProvider()),
          ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ],
        child: const MaterialApp(
          home: MainNavigationScreen(),
        ),
      ),
    );

    expect(find.byType(SearchAppBar), findsOneWidget);
    expect(find.text('Search your notes'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);

    // Initial state: single-column icon (Icons.grid_view_outlined shown to switch to grid)
    expect(find.byIcon(Icons.grid_view_outlined), findsOneWidget);
    expect(find.byIcon(Icons.view_agenda_outlined), findsNothing);

    // Tap toggle button -> switches to grid view (shows Icons.view_agenda_outlined to switch back)
    await tester.tap(find.byIcon(Icons.grid_view_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.view_agenda_outlined), findsOneWidget);
    expect(find.byIcon(Icons.grid_view_outlined), findsNothing);

    // Tap toggle button again -> switches back to single-column view
    await tester.tap(find.byIcon(Icons.view_agenda_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.grid_view_outlined), findsOneWidget);
  });

  testWidgets('MainNavigationScreen - tapping Create FAB opens NoteEditorScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
          ChangeNotifierProvider(create: (_) => HomeProvider()),
          ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ],
        child: const MaterialApp(
          home: MainNavigationScreen(),
        ),
      ),
    );

    expect(find.byType(FloatingActionButton), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(NoteEditorScreen), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Start writing your note...'), findsOneWidget);
  });

  testWidgets('MainNavigationScreen - tapping Check Box opens NoteEditorScreen in checklist mode', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
          ChangeNotifierProvider(create: (_) => HomeProvider()),
          ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ],
        child: const MaterialApp(
          home: MainNavigationScreen(),
        ),
      ),
    );

    final checkBoxButton = find.byTooltip('Check Box');
    expect(checkBoxButton, findsOneWidget);
    await tester.tap(checkBoxButton);
    await tester.pumpAndSettle();

    expect(find.byType(NoteEditorScreen), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.text('List item'), findsWidgets);

    // Test adding another checkbox via tapping "+ List item"
    await tester.tap(find.text('List item').last);
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(2));
  });

  testWidgets('NoteEditorScreen - pasting multiline text creates multiple checkbox items', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
          ChangeNotifierProvider(create: (_) => HomeProvider()),
          ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ],
        child: const MaterialApp(
          home: NoteEditorScreen(isChecklist: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsOneWidget);

    // Enter multiline text into the first checklist TextField
    final firstItemFinder = find.byType(TextField).last; // first TextField is Title, second is list item
    await tester.enterText(firstItemFinder, 'Apples\nBananas\nOranges');
    await tester.pumpAndSettle();

    // Now there should be 3 checkboxes
    expect(find.byType(Checkbox), findsNWidgets(3));
    expect(find.text('Apples'), findsOneWidget);
    expect(find.text('Bananas'), findsOneWidget);
    expect(find.text('Oranges'), findsOneWidget);
  });

  test('NoteEditorProvider.reorderUncheckedItem matches onReorderItem adjusted indices', () {
    final provider = NoteEditorProvider();
    addTearDown(provider.dispose);

    provider.init(
      NoteModel(
        id: 'n1',
        userId: 'u1',
        title: 'List',
        content: '☐ First\n☐ Second\n☐ Third',
        isPinned: false,
        isFavorite: false,
        createdAt: DateTime(2026),
      ),
    );

    // Move index 0 ('First') to adjusted index 2 (after 'Third')
    provider.reorderUncheckedItem(0, 2);
    expect(
      provider.uncheckedItems.map((e) => e.controller.text).toList(),
      ['Second', 'Third', 'First'],
    );

    // Move index 2 ('First') back to index 0
    provider.reorderUncheckedItem(2, 0);
    expect(
      provider.uncheckedItems.map((e) => e.controller.text).toList(),
      ['First', 'Second', 'Third'],
    );
  });

  test('HomeProvider.setSearchQuery updates searchQuery without errors when signed out', () {
    final provider = HomeProvider();
    addTearDown(provider.dispose);

    expect(provider.searchQuery, '');
    provider.setSearchQuery('groceries');
    expect(provider.searchQuery, 'groceries');
    expect(provider.pinnedNotes, isEmpty);
    expect(provider.recentNotes, isEmpty);
  });

  testWidgets('HomeScreen keeps SummaryStatsCard fixed at the top when scrolling notes area', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
          ChangeNotifierProvider(create: (_) => HomeProvider()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: HomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cardFinder = find.byType(SummaryStatsCard);
    expect(cardFinder, findsOneWidget);
    final initialTopLeft = tester.getTopLeft(cardFinder);

    // Drag the notes scroll area downward and upward
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -150));
    await tester.pump();
    expect(tester.getTopLeft(cardFinder), initialTopLeft);

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 150));
    await tester.pump();
    expect(tester.getTopLeft(cardFinder), initialTopLeft);
  });

  test('NoteEditorProvider.init only enables checklist mode when line starts with checkbox marker', () {
    final plainProvider = NoteEditorProvider();
    addTearDown(plainProvider.dispose);

    plainProvider.init(
      NoteModel(
        id: 'n-plain',
        userId: 'u1',
        title: 'Prose note',
        content: 'Use symbol ☐ inline without making a checklist.',
        isPinned: false,
        isFavorite: false,
        createdAt: DateTime(2026),
      ),
    );
    expect(plainProvider.isChecklistMode, isFalse);

    final checklistProvider = NoteEditorProvider();
    addTearDown(checklistProvider.dispose);

    checklistProvider.init(
      NoteModel(
        id: 'n-check',
        userId: 'u1',
        title: 'Tasks',
        content: '☐ Buy milk\n☑ Walk dog',
        isPinned: false,
        isFavorite: false,
        createdAt: DateTime(2026),
      ),
    );
    expect(checklistProvider.isChecklistMode, isTrue);
    expect(checklistProvider.uncheckedItems.length, 1);
    expect(checklistProvider.checkedItems.length, 1);
  });

  test('NoteEditorProvider.handleBackspaceAtStart deletes empty item and merges non-empty item', () {
    final provider = NoteEditorProvider();
    addTearDown(provider.dispose);

    provider.init(
      NoteModel(
        id: 'n-bs',
        userId: 'u1',
        title: 'List',
        content: '☐ Hello\n☐ \n☐ World',
        isPinned: false,
        isFavorite: false,
        createdAt: DateTime(2026),
      ),
    );

    expect(provider.checklistItems.length, 3);
    // Backspace on empty middle item removes it
    provider.handleBackspaceAtStart(1);
    expect(provider.checklistItems.length, 2);
    expect(provider.checklistItems.map((e) => e.controller.text).toList(), ['Hello', 'World']);

    // Backspace at start of 'World' merges it into 'Hello'
    provider.handleBackspaceAtStart(1);
    expect(provider.checklistItems.length, 1);
    expect(provider.checklistItems.first.controller.text, 'HelloWorld');
  });

  testWidgets('HomeScreen shows search-specific empty message when searchQuery has no matches', (WidgetTester tester) async {
    final homeProvider = HomeProvider();
    addTearDown(homeProvider.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BottomAppBarProvider()),
          ChangeNotifierProvider.value(value: homeProvider),
        ],
        child: const MaterialApp(
          home: Scaffold(body: HomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    homeProvider.setSearchQuery('nonexistent');
    await tester.pumpAndSettle();

    expect(find.text('No notes matching "nonexistent"'), findsOneWidget);
    expect(find.text('No recent notes found. Create your first note!'), findsNothing);
  });

  test('NoteEditorProvider preserves plain body text alongside embedded NEXT STEPS checklist', () {
    final provider = NoteEditorProvider();
    addTearDown(provider.dispose);

    provider.init(
      NoteModel(
        id: 'n-combined',
        userId: 'u1',
        title: 'Spring illustration palette',
        content:
            'Pull primary highlights from the macaw feather study.\n\n[NEXT STEPS]\n☑ Sample scarlet & teal swatches\n☐ Export cover crop for Home card',
        isPinned: false,
        isFavorite: false,
        createdAt: DateTime(2026),
      ),
    );

    expect(provider.isChecklistMode, isTrue);
    expect(
      provider.contentController.text,
      'Pull primary highlights from the macaw feather study.',
    );
    expect(provider.checklistTitleController.text, 'NEXT STEPS');
    expect(provider.uncheckedItems.length, 1);
    expect(provider.checkedItems.length, 1);

    final serialized = provider.buildSerializedContent();
    expect(serialized, contains('Pull primary highlights from the macaw feather study.'));
    expect(serialized, contains('[NEXT STEPS]'));
    expect(serialized, contains('☐ Export cover crop for Home card'));
    expect(serialized, contains('☑ Sample scarlet & teal swatches'));
  });

  test('NoteEditorProvider.toggleChecklistMode adds checklist without losing plain text', () {
    final provider = NoteEditorProvider();
    addTearDown(provider.dispose);

    provider.init(
      NoteModel(
        id: 'n-body',
        userId: 'u1',
        title: 'Palette',
        content: 'Keep backgrounds on cool off-white.',
        isPinned: false,
        isFavorite: false,
        createdAt: DateTime(2026),
      ),
    );

    expect(provider.isChecklistMode, isFalse);
    provider.toggleChecklistMode();

    expect(provider.isChecklistMode, isTrue);
    expect(provider.contentController.text, 'Keep backgrounds on cool off-white.');
    expect(provider.checklistItems.length, 1);
  });
}
