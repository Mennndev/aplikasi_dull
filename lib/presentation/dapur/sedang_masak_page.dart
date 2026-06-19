import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';

class SedangMasakPage
    extends StatefulWidget {

  const SedangMasakPage({
    super.key,
  });

  @override
  State<SedangMasakPage>
  createState() =>
      _SedangMasakPageState();
}

class _SedangMasakPageState
    extends State<SedangMasakPage>{

  List orders = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future loadData() async {

    orders =
    await DatabaseHelper.instance
        .getCookingOrders();

    setState(() {});
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          "Sedang Dimasak",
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
              const Text(
                "Sedang dimasak",
              ),

              trailing:
              ElevatedButton(

                onPressed: () async {

                  await DatabaseHelper
                      .instance
                      .finishCooking(
                    order['id'],
                  );

                  loadData();
                },

                child:
                const Text(
                  "SELESAI",
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}