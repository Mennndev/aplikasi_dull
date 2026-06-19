import 'package:flutter/material.dart';

import 'antrian_masak_page.dart';
import 'sedang_masak_page.dart';

class DapurDashboard extends StatefulWidget {
  const DapurDashboard({super.key});

  @override
  State<DapurDashboard> createState() =>
      _DapurDashboardState();
}

class _DapurDashboardState
    extends State<DapurDashboard> {

  int currentIndex = 0;

  final pages = [
    const AntrianMasakPage(),
    const SedangMasakPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(

        selectedIndex: currentIndex,

        onDestinationSelected: (value) {
          setState(() {
            currentIndex = value;
          });
        },

        destinations: const [

          NavigationDestination(
            icon: Icon(Icons.list),
            label: "Antrian",
          ),

          NavigationDestination(
            icon: Icon(Icons.restaurant),
            label: "Masak",
          ),

        ],
      ),
    );
  }
}