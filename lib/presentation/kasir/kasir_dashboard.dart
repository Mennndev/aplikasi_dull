import 'package:flutter/material.dart';
import 'input_pesanan_page.dart';

class KasirDashboard
    extends StatefulWidget {

  const KasirDashboard({
    super.key,
  });

  @override
  State<KasirDashboard>
  createState() =>
      _KasirDashboardState();
}

class _KasirDashboardState
    extends State<KasirDashboard>{

  int currentIndex = 0;

  final pages = [

    const InputPesananPage(),

    const Center(
      child: Text(
        "Pembayaran",
      ),
    ),

    const Center(
      child: Text(
        "Monitor Dapur",
      ),
    ),

    const Center(
      child: Text(
        "Riwayat",
      ),
    ),
  ];

  @override
  Widget build(BuildContext context){

    return Scaffold(

      body:
      pages[currentIndex],

      bottomNavigationBar:
      NavigationBar(

        selectedIndex:
        currentIndex,

        onDestinationSelected:
        (value){

          setState(() {

            currentIndex =
            value;

          });
        },

        destinations:
        const [

          NavigationDestination(
            icon:
            Icon(Icons.receipt),
            label:
            "Pesanan",
          ),

          NavigationDestination(
            icon:
            Icon(Icons.payment),
            label:
            "Pembayaran",
          ),

          NavigationDestination(
            icon:
            Icon(Icons.restaurant),
            label:
            "Dapur",
          ),

          NavigationDestination(
            icon:
            Icon(Icons.history),
            label:
            "Riwayat",
          ),
        ],
      ),
    );
  }
}