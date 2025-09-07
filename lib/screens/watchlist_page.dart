import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';
import '../widgets/stock_card.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  @override
  void initState() {
    super.initState();
    // preload watchlist quotes
    Future.microtask(() =>
        Provider.of<StockProvider>(context, listen: false)
            .refreshWatchlistQuotes());
  }

  void _confirmDelete(String symbol) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to remove $symbol from watchlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<StockProvider>(context, listen: false)
                  .toggleWatchlist(symbol);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$symbol removed from watchlist')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<StockProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: prov.watchlist.isEmpty
          ? const Center(child: Text('No symbols in watchlist.'))
          : ListView.builder(
              itemCount: prov.watchlist.length,
              itemBuilder: (context, index) {
                final symbol = prov.watchlist[index];
                final quote = prov.watchlistQuotes[symbol];

                return ListTile(
                  title: quote == null ? Text(symbol) : StockCard(stock: quote),
                  subtitle: quote == null ? const Text("Loading...") : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(symbol),
                  ),
                );
              },
            ),
    );
  }
}
