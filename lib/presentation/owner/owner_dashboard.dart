import 'package:flutter/material.dart';

import 'crud_menu_page.dart';
import 'laporan_page.dart';
import 'monitor_live_page.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() =>
      _OwnerDashboardState();
}

class _OwnerDashboardState
    extends State<OwnerDashboard> {

  int currentIndex = 0;

  final pages = [
    const LaporanPage(),
    const CrudMenuPage(),
    const MonitorLivePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(

        selectedIndex: currentIndex,

        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        destinations: const [

          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: "Laporan",
          ),

          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: "Menu",
          ),

          NavigationDestination(
            icon: Icon(Icons.monitor),
            label: "Monitor",
          ),

        ],
      ),
    );
  }
}