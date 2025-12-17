import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:notely_offline/models/note.dart';
import 'package:notely_offline/screens/home_screen.dart';
import 'package:notely_offline/services/storage_service.dart';

// Use a Fake instead of a Mock to avoid ChangeNotifier stubbing issues
class FakeStorageService extends StorageService {
  @override
  bool get isInitialized => true;

  @override
  List<Note> get notes => [
        Note.create(title: 'Test Note 1', body: 'Body 1', tags: ['Work']),
        Note.create(title: 'Test Note 2', body: 'Body 2', tags: ['Personal']),
      ];

  @override
  Future<void> init() async {
    // No-op for fake
  }
}

void main() {
  testWidgets('HomeScreen displays notes', (WidgetTester tester) async {
    final fakeStorage = FakeStorageService();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<StorageService>.value(
          value: fakeStorage,
          child: const HomeScreen(),
        ),
      ),
    );

    // Verify app title
    expect(find.text('Notely'), findsOneWidget);

    // Verify search bar
    expect(find.text('Search your thoughts...'), findsOneWidget);

    // Verify notes are displayed
    expect(find.text('Test Note 1'), findsOneWidget);
    expect(find.text('Test Note 2'), findsOneWidget);

    // Verify tags
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('PERSONAL'), findsOneWidget);
  });

  testWidgets('HomeScreen filters notes', (WidgetTester tester) async {
    final fakeStorage = FakeStorageService();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<StorageService>.value(
          value: fakeStorage,
          child: const HomeScreen(),
        ),
      ),
    );

    // Tap on 'Work' filter
    await tester.tap(find.text('Work'));
    await tester.pump();

    // The HomeScreen uses `storage.notes` and filters them LOCALLY in the build method.
    // So even if the Fake returns all notes, the UI should filter them.

    expect(find.text('Test Note 1'), findsOneWidget);
    expect(find.text('Test Note 2'), findsNothing);
  });
}
