import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() =>
      _PembayaranPageState();
}

class _PembayaranPageState
    extends State<PembayaranPage> {

  List orders = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future loadData() async {

    orders =
    await DatabaseHelper.instance
        .getPendingPayments();

    setState(() {});
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          "Pembayaran",
        ),
      ),

      body: ListView.builder(

        itemCount: orders.length,

        itemBuilder:(context,index){

          final order =
          orders[index];
          final isPending =
              order['status'] ==
                  'pending_payment';

          return Card(

            child: ListTile(

              title: Text(
                "Meja ${order['table_number']}",
              ),

              subtitle: Text(
                "Rp ${order['total']} • ${isPending ? 'Menunggu Pembayaran' : 'Sudah Dibayar'}",
              ),

              trailing:
              ElevatedButton(

                onPressed: !isPending
                    ? null
                    : () async {

                  await DatabaseHelper
                      .instance
                      .verifyPayment(
                    order['id'],
                  );

                  await loadData();

                  if(!mounted)return;

                  ScaffoldMessenger
                      .of(context)
                      .showSnackBar(

                    const SnackBar(

                      backgroundColor:
                      Colors.green,

                      content:
                      Text(
                        "Pembayaran Berhasil",
                      ),
                    ),
                  );
                },

                child:
                Text(
                  isPending
                  ? "BAYAR"
                  : "LUNAS",
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}