import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../login/login_page.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  int totalRevenue = 0;
  List bestSelling = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLaporan();
  }

  Future<void> loadLaporan() async {
    setState(() {
      isLoading = true;
    });

    final revenue = await DatabaseHelper.instance.getTotalRevenue();
    final products = await DatabaseHelper.instance.getBestSellingProducts();

    if (!mounted) return;
    setState(() {
      totalRevenue = revenue;
      bestSelling = products;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Grafik & Omzet"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadLaporan,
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
        onRefresh: loadLaporan,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Total Pendapatan (Pesanan Selesai):",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Rp $totalRevenue",
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "10 Produk Terlaris (Best Selling)",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  bestSelling.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Center(child: Text("Belum ada rekaman data produk terjual.")),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: bestSelling.length,
                          itemBuilder: (context, index) {
                            final item = bestSelling[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange.shade100,
                                child: Text("${index + 1}", style: const TextStyle(color: Colors.orange)),
                              ),
                              title: Text(item['menu_name'] ?? 'Menu Tidak Diketahui', style: const TextStyle(fontWeight: FontWeight.w500)),
                              trailing: Text(
                                "${item['total_sold']} Terjual",
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                              ),
                            );
                          },
                        ),
                ],
              ),
      ),
    );
  }
}