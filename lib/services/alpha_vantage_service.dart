import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock_quote.dart';
import '../models/historical_point.dart';
import '../config.dart';

class AlphaVantageService {
  final String _base = "https://www.alphavantage.co/query";
  final String _key = ALPHA_VANTAGE_API_KEY;

  Future<StockQuote> fetchQuote(String symbol) async {
    final uri = Uri.parse("$_base?function=GLOBAL_QUOTE&symbol=$symbol&apikey=$_key");
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    final body = json.decode(res.body);

    if (body.containsKey("Global Quote") && body["Global Quote"].isNotEmpty) {
      return StockQuote.fromAlphaVantage(body);
    } else if (body.containsKey("Note")) {
      throw Exception("API limit exceeded. Try again later.");
    } else {
      throw Exception("No data for symbol: $symbol");
    }
  }

  // --- Historical Data (TIME_SERIES_DAILY) ---
  Future<List<HistoricalPoint>> fetchHistory(String symbol) async {
    final uri = Uri.parse("$_base?function=TIME_SERIES_DAILY&symbol=$symbol&apikey=$_key");
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    final body = json.decode(res.body);

    if (body.containsKey("Time Series (Daily)")) {
      final Map<String, dynamic> series = body["Time Series (Daily)"];
      return series.entries.map((e) {
        final date = DateTime.parse(e.key);
        final close = double.tryParse(e.value["4. close"]) ?? 0.0;
        return HistoricalPoint(time: date, close: close);
      }).toList().reversed.toList(); // oldest → newest
    } else {
      throw Exception("No history available for $symbol");
    }
  }

  // --- Company Overview ---
  Future<Map<String, dynamic>> fetchCompanyOverview(String symbol) async {
    final uri = Uri.parse("$_base?function=OVERVIEW&symbol=$symbol&apikey=$_key");
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    final body = json.decode(res.body);

    if (body.isEmpty) throw Exception("No overview found for $symbol");
    return body;
  }
}
