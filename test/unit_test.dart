import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:notely_offline/models/note.dart';
import 'package:notely_offline/services/storage_service.dart';

void main() {
  group('Note Model Tests', () {
    test('Note creation should have valid fields', () {
      final note = Note.create(
        title: 'Test Note',
        body: 'This is a test note.',
        tags: ['test'],
      );

      expect(note.title, 'Test Note');
      expect(note.body, 'This is a test note.');
      expect(note.tags, contains('test'));
      expect(note.createdAt, isNotNull);
      expect(note.updatedAt, isNotNull);
      expect(note.id, isNotNull);
    });
  });

  group('Storage Service Tests', () {
    late StorageService storageService;

    setUp(() async {
      storageService = StorageService();
      // Mocking Hive init and box opening is complex without extra packages like mockito.
      // For this test, we might just verify initialization logic or structure,
      // but running full Hive tests requires a flutter driver or integration test context usually.
      // However, for unit testing logic that depends on Hive, we usually mock the Box.
    });

    // Since we cannot easily mock Hive in this environment without mockito and setup,
    // we will stick to verifying the Note model logic which is pure Dart.
  });
}
