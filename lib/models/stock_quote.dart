class StockQuote {
  final String symbol;
  final String? name;
  final double price;
  final double change;
  final double changePercent;

  StockQuote({
    required this.symbol,
    this.name,
    required this.price,
    required this.change,
    required this.changePercent,
  });

  factory StockQuote.fromAlphaVantage(Map<String, dynamic> json) {
    final q = json['Global Quote'] ?? {};
    double parseDouble(String? s) {
      if (s == null) return 0.0;
      return double.tryParse(s) ?? 0.0;
    }

    return StockQuote(
      symbol: q['01. symbol'] ?? '',
      name: null,
      price: parseDouble(q['05. price']),
      change: parseDouble(q['09. change']),
      changePercent: parseDouble((q['10. change percent'] ?? '').toString().replaceAll('%', '')),
    );
  }
}
