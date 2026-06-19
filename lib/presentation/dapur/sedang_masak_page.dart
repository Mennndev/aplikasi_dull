import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../login/login_page.dart'; // Import halaman login

class SedangMasakPage extends StatefulWidget {
  const SedangMasakPage({super.key});

  @override
  State<SedangMasakPage> createState() => _SedangMasakPageState();
}

class _SedangMasakPageState extends State<SedangMasakPage> {
  List orders = [];
  bool isLoading = true; // Tambahkan indikator loading

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Ubah menjadi Future<void> agar kompatibel dengan RefreshIndicator
  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    final data = await DatabaseHelper.instance.getCookingOrders();

    if (!mounted) return;
    setState(() {
      orders = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sedang Dimasak"),
        actions: [
          // Tombol Refresh Manual
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData,
          ),
          // Tombol Logout
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Konfirmasi Logout"),
                  content: const Text("Apakah Anda yakin ingin keluar dari akun dapur?"),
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
            : orders.isEmpty
                ? ListView(
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                      const Center(
                        child: Column(
                          children: [
                            Icon(Icons.soup_kitchen, size: 64, color: Colors.grey),
                            SizedBox(height: 10),
                            Text(
                              "Tidak ada pesanan yang sedang dimasak",
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (_, index) {
                      final order = orders[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: ListTile(
                          title: Text(
                            "Meja ${order['table_number']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (order['order_number'] != null)
                                Text("No: ${order['order_number']}"),
                              const Text(
                                "Sedang dimasak",
                                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            onPressed: () async {
                              await DatabaseHelper.instance.finishCooking(
                                order['id'],
                              );
                              loadData(); // Muat ulang data setelah menekan tombol selesai
                            },
                            child: const Text("SELESAI", style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}