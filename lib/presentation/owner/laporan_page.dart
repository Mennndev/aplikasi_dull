import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/database/database_helper.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() =>
      _LaporanPageState();
}

class _LaporanPageState
    extends State<LaporanPage> {

  int revenue = 0;
  int totalOrders = 0;
  int completedOrders = 0;

  List products = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future loadData() async {

    revenue =
        await DatabaseHelper.instance
            .getTotalRevenue();

    totalOrders =
        await DatabaseHelper.instance
            .getTotalOrders();

    completedOrders =
        await DatabaseHelper.instance
            .getCompletedOrders();

    products =
        await DatabaseHelper.instance
            .getBestSellingProducts();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
            const Text("Laporan Owner"),
      ),

      body: SingleChildScrollView(

        padding:
            const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(
              "Dashboard Statistik",
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [

                Expanded(
                  child:
                      buildStatCard(
                    "Omset",
                    "Rp $revenue",
                    Icons.payments,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child:
                      buildStatCard(
                    "Pesanan",
                    totalOrders
                        .toString(),
                    Icons.receipt,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            buildStatCard(
              "Pesanan Selesai",
              completedOrders
                  .toString(),
              Icons.check_circle,
            ),

            const SizedBox(height: 25),

            const Text(
              "Grafik Penjualan",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(

                  gridData:
                      const FlGridData(
                    show: true,
                  ),

                  borderData:
                      FlBorderData(
                    show: true,
                  ),

                  lineBarsData: [

                    LineChartBarData(
                      isCurved: true,

                      spots: const [

                        FlSpot(1, 150),

                        FlSpot(2, 300),

                        FlSpot(3, 250),

                        FlSpot(4, 500),

                        FlSpot(5, 450),

                        FlSpot(6, 600),

                        FlSpot(7, 700),
                      ],
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Produk Terlaris",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            ...products.asMap().entries.map(
              (entry) {

                int index =
                    entry.key;

                var product =
                    entry.value;

                return Card(

                  child: ListTile(

                    leading: CircleAvatar(
                      child: Text(
                        "${index + 1}",
                      ),
                    ),

                    title: Text(
                      product[
                          'menu_name'],
                    ),

                    trailing: Text(
                      "${product['total_sold']}x",
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildStatCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(

      elevation: 4,

      child: Padding(

        padding:
            const EdgeInsets.all(16),

        child: Column(

          children: [

            Icon(
              icon,
              size: 40,
            ),

            const SizedBox(height: 10),

            Text(
              title,
              style:
                  const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              value,
              style:
                  const TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}