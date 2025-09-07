import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/stock_card.dart';
import 'watchlist_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();

  void _search() {
    final s = _controller.text.trim().toUpperCase();
    if (s.isEmpty) return;

    final prov = Provider.of<StockProvider>(context, listen: false);
    prov.fetchQuote(s);
    prov.fetchHistory(s); // also load history for mini chart
    prov.fetchOverview(s); // also load company overview
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<StockProvider>(context);
    final themeProv = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Quote App'),
        actions: [
          // Theme toggle
          IconButton(
            icon: Icon(themeProv.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProv.toggleTheme(),
          ),
          // Watchlist navigation
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WatchlistPage()),
            ),
          ),
        ],
      ),
      body: Padding(
  padding: const EdgeInsets.all(16.0),
  child: Column(
    children: [
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                  labelText: 'Enter symbol (e.g. AAPL, MSFT)'),
              onSubmitted: (_) => _search(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: _search, child: const Text('Search')),
        ],
      ),
      const SizedBox(height: 16),

      if (prov.loading) const LinearProgressIndicator(),
      if (prov.error != null)
        Card(
          color: Colors.red[200],
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text('Error: ${prov.error}'),
          ),
        ),
      if (prov.quote != null)
        StockCard(stock: prov.quote!)
      else if (!prov.loading && prov.error == null)
        const Expanded(
          child: Center(child: Text('Search a symbol to begin.')),
        ),
    ],
  ),
),

    );
  }
}
