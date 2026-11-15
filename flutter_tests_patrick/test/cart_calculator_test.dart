import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tests_patrick/utils/cart_calculator.dart';

void main()
{
  group
  ('CartCalculator',()
    {
      test("The add item button increses subtotal",
        ()
        {
          CartCalculator c = CartCalculator();
          c.addItem(15.0);
          expect(c.subtotal,15.0);
          c.addItem(6.5,quantity:2);
          expect(c.subtotal,28.0);
        }
      );

      test("Tax and discount is applied properly",
        ()
        {
          CartCalculator c = CartCalculator();
          c.addItem(100.0);
          double total = c.calculateTotal(taxRate:0.08,discount:10.0);
          expect(total,97.20);
        }
      );

      test("Clearing the cart resets the sub total to zero",
        ()
        {
          CartCalculator c = CartCalculator();
          c.addItem(50.0);
          c.clearCart();
          expect(c.subtotal,0.0);
        }
      );

      test("An error is thrown when a negative price is entered",
        ()
        {
          CartCalculator c = CartCalculator();
          expect(()=>c.addItem(-4.0), throwsA(isA<ArgumentError>()));
        }
      );
    }
  );
}