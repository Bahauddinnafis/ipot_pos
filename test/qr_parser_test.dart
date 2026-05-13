import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_pos/features/customer_ordering/presentation/pages/scanner_page.dart';

void main() {
  test('parseTableIdFromQr returns table id for valid ipot QR', () {
    expect(parseTableIdFromQr('ipot://table/T001'), 'T001');
  });

  test('parseTableIdFromQr rejects invalid QR', () {
    expect(parseTableIdFromQr('https://example.com/table/T001'), isNull);
    expect(parseTableIdFromQr('ipot://invalid/T001'), isNull);
  });
}