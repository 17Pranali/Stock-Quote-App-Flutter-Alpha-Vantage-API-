import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../models/historical_point.dart';

class StockDetailsPage extends StatefulWidget {
  final String symbol;
  const StockDetailsPage({super.key, required this.symbol});

  @override
  State<StockDetailsPage> createState() => _StockDetailsPageState();
}

class _StockDetailsPageState extends State<StockDetailsPage> {
  @override
  void initState() {
    super.initState();
    final prov = Provider.of<StockProvider>(context, listen: false);
    prov.fetchHistory(widget.symbol);
    prov.fetchOverview(widget.symbol);
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<StockProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("${widget.symbol} Details")),
      body: (prov.history == null || prov.history!.isEmpty)
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // --- Company Overview ---
                if (prov.overview != null && prov.overview!.isNotEmpty) ...[
                  Text(
                    prov.overview!["Name"] ?? widget.symbol,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    runSpacing: 8,
                    spacing: 16,
                    children: [
                      _infoChip("Market Cap",
                          prov.overview!["MarketCapitalization"]),
                      _infoChip("P/E Ratio", prov.overview!["PERatio"]),
                      _infoChip("EPS", prov.overview!["EPS"]),
                      _infoChip("Sector", prov.overview!["Sector"]),
                      _infoChip("Industry", prov.overview!["Industry"]),
                    ],
                  ),
                  const Divider(height: 32),
                ] else
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      "Overview not available",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),

                // --- Historical Price Chart ---
                SizedBox(
                  height: 300,
                  child: SfCartesianChart(
                    primaryXAxis: DateTimeAxis(),
                    primaryYAxis: NumericAxis(),
                    zoomPanBehavior: ZoomPanBehavior(
                      enablePanning: true,
                      enablePinching: true,
                    ),
                    series: <ChartSeries>[
                      LineSeries<HistoricalPoint, DateTime>(
                        dataSource: prov.history ?? [],
                        xValueMapper: (d, _) => d.time,
                        yValueMapper: (d, _) => d.close,
                        color: Colors.blue,
                        width: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _infoChip(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Chip(
      label: Text("$label: $value"),
      backgroundColor: Colors.grey.shade200,
    );
  }
}
