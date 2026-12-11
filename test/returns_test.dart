import 'package:ecom_app/order/models/return_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('return state parses eligibility, items, reasons and past returns', () {
    final state = ReturnState.fromJson({
      'can_return': true,
      'reason': null,
      'deadline': '2026-12-31T00:00:00Z',
      'window_days': 30,
      'items': [
        {'product_id': 7, 'title': 'Shoe', 'price': '30.00', 'quantity': 2, 'size': '42', 'color': ''},
      ],
      'reasons': [
        {'value': 'wrong_size', 'label': "Doesn't fit"},
      ],
      'returns': [
        {
          'id': 1, 'order': 9, 'items': [], 'reason_label': "Doesn't fit",
          'status': 'refunded', 'status_label': 'Refunded', 'refund_amount': '27.00',
          'staff_note': '', 'created_date': '2026-12-01T00:00:00Z',
        },
      ],
    });
    expect(state.canReturn, isTrue);
    expect(state.items.single.variant, '42');
    expect(state.reasons.single, ('wrong_size', "Doesn't fit"));
    final past = state.returns.single;
    expect(past.isClosed, isTrue);
    expect(past.refundAmount, 27.0);
    expect(past.nextStep, contains('original payment method'));
  });
}
