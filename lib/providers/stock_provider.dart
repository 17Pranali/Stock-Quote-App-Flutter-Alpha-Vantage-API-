import 'dart:async';
import 'package:flutter/material.dart';
import '../models/stock_quote.dart';
import '../models/historical_point.dart';
import '../services/alpha_vantage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StockProvider with ChangeNotifier {
  final AlphaVantageService _api;
  StockProvider({AlphaVantageService? api})
      : _api = api ?? AlphaVantageService();

  StockQuote? quote;
  List<HistoricalPoint>? history;
  Map<String, dynamic>? overview;
  bool _loading = false;
String? _error;

bool get loading => _loading;
String? get error => _error;

  List<String> _watchlist = [];

  List<String> get watchlist => _watchlist;

  // --- QUOTE ---
  Future<void> fetchQuote(String symbol) async {
  _loading = true;
  _error = null;
  notifyListeners();

  try {
    quote = await _api.fetchQuote(symbol);
  } catch (e) {
    _error = e.toString();
    quote = null;
  }

  _loading = false;
  notifyListeners();
}


  // --- HISTORY ---
  Future<void> fetchHistory(String symbol) async {
  _loading = true;
  _error = null;
  notifyListeners();

  try {
    history = await _api.fetchHistory(symbol);
  } catch (e) {
    _error = e.toString();
    history = [];
  }

  _loading = false;
  notifyListeners();
}

  // --- OVERVIEW ---
  Future<void> fetchOverview(String symbol) async {
    try {
      overview = await _api.fetchCompanyOverview(symbol);
      notifyListeners();
    } catch (e) {
      overview = null;
      throw Exception("Error fetching overview: $e");
    }
  }

  // --- WATCHLIST ---
  Map<String, StockQuote> _watchlistQuotes = {};
Map<String, StockQuote> get watchlistQuotes => _watchlistQuotes;

Future<void> refreshWatchlistQuotes() async {
  _watchlistQuotes = {}; // clear old
  for (final symbol in _watchlist) {
    try {
      final q = await _api.fetchQuote(symbol);
      _watchlistQuotes[symbol] = q;
    } catch (e) {
      debugPrint("Error fetching $symbol: $e");
    }
  }
  notifyListeners();
}


  Future<void> toggleWatchlist(String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    if (_watchlist.contains(symbol)) {
      _watchlist.remove(symbol);
    } else {
      _watchlist.add(symbol);
    }
    await prefs.setStringList('watchlist', _watchlist);
    notifyListeners();
  }
}
