import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/stock_quote.dart';
import '../providers/stock_provider.dart';
import '../screens/stock_details_page.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../models/historical_point.dart';

class StockCard extends StatelessWidget {
  final StockQuote stock;
  final List<HistoricalPoint>? history; // optional mini chart data
  const StockCard({super.key, required this.stock, this.history});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StockProvider>(context);
    final inWatch = provider.watchlist.contains(stock.symbol);
    final changeColor = stock.change >= 0 ? Colors.green : Colors.red;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => StockDetailsPage(symbol: stock.symbol)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Symbol + Bookmark ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: Icon(
                      inWatch ? Icons.bookmark : Icons.bookmark_border,
                      color: inWatch ? Colors.blueAccent : Colors.grey,
                    ),
                    onPressed: () => provider.toggleWatchlist(stock.symbol),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // --- Price + Change ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Price: ${stock.price.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        stock.change.toStringAsFixed(2),
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: changeColor),
                      ),
                      Text(
                        "(${stock.changePercent.toStringAsFixed(2)}%)",
                        style: TextStyle(color: changeColor),
                      ),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 12),

              // --- Mini Chart ---
              if (history != null && history!.isNotEmpty)
                SizedBox(
                  height: 80,
                  child: SfCartesianChart(
                    margin: EdgeInsets.zero,
                    primaryXAxis: DateTimeAxis(isVisible: false),
                    primaryYAxis: NumericAxis(isVisible: false),
                    plotAreaBorderWidth: 0,
                    series: <ChartSeries>[
                      LineSeries<HistoricalPoint, DateTime>(
                        dataSource: history!,
                        xValueMapper: (d, _) => d.time,
                        yValueMapper: (d, _) => d.close,
                        color: changeColor,
                        width: 2,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
