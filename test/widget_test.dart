import 'package:flutter_test/flutter_test.dart';
import 'package:pickup/core/constants/app_constants.dart';
import 'package:pickup/core/constants/app_strings.dart';
import 'package:pickup/core/utils/formatters.dart';
import 'package:pickup/core/utils/validators.dart';
import 'package:pickup/models/product_model.dart';
import 'package:pickup/providers/cart_provider.dart';

void main() {
  test('App name is Sisig Express', () {
    expect(AppStrings.appName, 'Sisig Express');
  });

  test('CartProvider adds, increments, caps at max, and clears', () {
    final cart = CartProvider();
    final product = MockProducts.all.first;

    cart.addItem(product);
    expect(cart.totalItemCount, 1);
    expect(cart.totalAmount, product.price);

    for (var i = 0; i < AppConstants.maxCartItems + 5; i++) {
      cart.addItem(product);
    }
    expect(cart.quantityOf(product.id), AppConstants.maxCartItems);

    cart.clear();
    expect(cart.isEmpty, isTrue);
  });

  test('Validators and Formatters validate PH numbers and currency', () {
    expect(Validators.phone('09171234567'), isNull);
    expect(Validators.phone('1234'), isNotNull);
    expect(Formatters.peso(155), contains('155.00'));
  });
}
