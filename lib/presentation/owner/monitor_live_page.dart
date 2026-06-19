import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../login/login_page.dart';

class MonitorLivePage extends StatefulWidget {
  const MonitorLivePage({super.key});

  @override
  State<MonitorLivePage> createState() => _MonitorLivePageState();
}

class _MonitorLivePageState extends State<MonitorLivePage> {
  int totalOrders = 0;
  int completedOrders = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    final total = await DatabaseHelper.instance.getTotalOrders();
    final completed = await DatabaseHelper.instance.getCompletedOrders();

    if (!mounted) return;
    setState(() {
      totalOrders = total;
      completedOrders = completed;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monitor Live"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Konfirmasi Logout"),
                  content: const Text("Apakah Anda yakin ingin keluar dari akun owner?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Batal"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text("Keluar", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.receipt, color: Colors.blue, size: 40),
                      title: const Text("Total Semua Pesanan"),
                      trailing: Text(
                        "$totalOrders",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green, size: 40),
                      title: const Text("Pesanan Selesai (Completed)"),
                      trailing: Text(
                        "$completedOrders",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}