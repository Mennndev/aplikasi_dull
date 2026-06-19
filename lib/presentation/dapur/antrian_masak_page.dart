import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';

class AntrianMasakPage
    extends StatefulWidget {

  const AntrianMasakPage({
    super.key,
  });

  @override
  State<AntrianMasakPage>
  createState() =>
      _AntrianMasakPageState();
}

class _AntrianMasakPageState
    extends State<AntrianMasakPage>{

  List orders = [];

  @override
  void initState() {
    super.initState();
    loadQueue();
  }

  Future loadQueue() async {

    orders =
    await DatabaseHelper.instance
        .getKitchenQueue();

    setState(() {});
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          "Antrian Dapur",
        ),
      ),

      body: ListView.builder(

        itemCount:
        orders.length,

        itemBuilder:
        (_,index){

          final order =
          orders[index];

          return Card(

            child:
            ListTile(

              title:
              Text(
                "Meja ${order['table_number']}",
              ),

              subtitle:
              Text(
                "Total Rp ${order['total']}",
              ),

              trailing:
              ElevatedButton(

                onPressed: () async {

                  await DatabaseHelper
                      .instance
                      .startCooking(
                    order['id'],
                  );

                  loadQueue();
                },

                child:
                const Text(
                  "MASAK",
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}