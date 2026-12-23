import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/controller/item_controller.dart';

void main() {
  test('a deleted portion photo is sent as remove_image', () {
    final row = CatalogVariant(id: 368, name: 'Small', price: 1, removeImage: true);
    expect(row.toUpdateJson(), {
      'id': 368,
      'name': 'Small',
      'price': 1,
      'selection_requirement': 'optional',
      'remove_image': true,
    });
  });

  test('a portion whose photo was not touched keeps it', () {
    final row = CatalogVariant(id: 368, name: 'Small', price: 1);
    expect(row.toUpdateJson().containsKey('remove_image'), isFalse);
  });

  test('a new portion has no saved photo to remove', () {
    final row = CatalogVariant(name: 'Small', price: 1, removeImage: true);
    expect(row.toUpdateJson(), {
      'name': 'Small',
      'price': 1,
      'selection_requirement': 'optional',
    });
  });
}
