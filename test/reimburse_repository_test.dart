import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_akhdani/models/reimburse_request.dart';
import 'package:test_akhdani/services/reimburse_repository.dart';

void main() {
  test('stores reimbursement requests locally for later sync', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ReimburseRepository(prefs);

    final request = ReimburseRequest(
      id: 'request-1',
      date: DateTime(2026, 5, 29),
      mealLocation: 'Akhdani Cafeteria',
      totalCost: 45000,
      createdAt: DateTime(2026, 5, 29, 12),
    );

    await repository.save(request);

    final saved = await repository.getAll();
    final pending = await repository.getPendingSync();

    expect(saved, hasLength(1));
    expect(saved.single.mealLocation, 'Akhdani Cafeteria');
    expect(saved.single.totalCost, 45000);
    expect(pending.single.id, 'request-1');
  });

  test('marks local reimbursement request as synced', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ReimburseRepository(prefs);

    await repository.save(
      ReimburseRequest(
        id: 'request-2',
        date: DateTime(2026, 5, 29),
        mealLocation: 'Client Lunch',
        totalCost: 82000,
        createdAt: DateTime(2026, 5, 29, 13),
      ),
    );

    await repository.markSynced('request-2');

    final saved = await repository.getAll();
    final pending = await repository.getPendingSync();

    expect(saved.single.isSynced, isTrue);
    expect(pending, isEmpty);
  });
}
