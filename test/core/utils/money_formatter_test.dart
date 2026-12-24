import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/core/utils/money_formatter.dart';

void main() {
  test('formatCents adds the dollar sign, commas and two decimals', () {
    expect(formatCents(0), r'$0.00');
    expect(formatCents(5), r'$0.05');
    expect(formatCents(999), r'$9.99');
    expect(formatCents(100000), r'$1,000.00');
    expect(formatCents(123456789), r'$1,234,567.89');
  });
}
