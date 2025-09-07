import 'package:flutter_test/flutter_test.dart';
import 'package:stock_quote_app/services/alpha_vantage_service.dart';

void main() {
  test('fetchQuote throws for invalid symbol', () async {
    final svc = AlphaVantageService();
    try {
      await svc.fetchQuote('INVALID_SYMBOL_12345');
      fail('Expected exception');
    } catch (e) {
      expect(e.toString().toLowerCase(), contains('no data'));
    }
  });
}
