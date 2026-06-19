import 'package:flutter/material.dart';
import 'crud_menu_page.dart';
import 'laporan_page.dart';
import 'monitor_live_page.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  int currentIndex = 0;

  // Daftar halaman anak yang diatur oleh tab bar bawah
  final pages = [
    const MonitorLivePage(),
    const CrudMenuPage(),
    const LaporanPage(),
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
            icon: Icon(Icons.dashboard),
            label: "Monitor Live",
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: "Kelola Menu",
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: "Laporan",
          ),
        ],
      ),
    );
  }
}