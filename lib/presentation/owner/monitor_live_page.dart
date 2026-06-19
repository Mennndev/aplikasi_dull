import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';

class MonitorLivePage extends StatefulWidget {
  const MonitorLivePage({super.key});

  @override
  State<MonitorLivePage> createState() =>
      _MonitorLivePageState();
}

class _MonitorLivePageState
    extends State<MonitorLivePage> {

  List pending = [];
  List cooking = [];
  List completed = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future loadData() async {

    pending =
    await DatabaseHelper.instance
        .getOrdersByStatus(
      'pending_payment',
    );

    cooking =
    await DatabaseHelper.instance
        .getOrdersByStatus(
      'cooking',
    );

    completed =
    await DatabaseHelper.instance
        .getOrdersByStatus(
      'completed',
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          "Monitor Live",
        ),
      ),

      body: ListView(

        children: [

          buildSection(
            "Menunggu Pembayaran",
            pending,
          ),

          buildSection(
            "Sedang Dimasak",
            cooking,
          ),

          buildSection(
            "Selesai",
            completed,
          ),

        ],
      ),
    );
  }

  Widget buildSection(
      String title,
      List data) {

    return Card(

      margin:
      const EdgeInsets.all(10),

      child: Padding(
        padding:
        const EdgeInsets.all(10),

        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            Text(
              title,
              style:
              const TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const Divider(),

            ...data.map((e){

              return ListTile(
                title:
                Text(
                  "Meja ${e['table_number']}",
                ),
                subtitle:
                Text(
                  "Rp ${e['total']}",
                ),
              );
            })
          ],
        ),
      ),
    );
  }
}