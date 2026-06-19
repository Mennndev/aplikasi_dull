import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key});

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  List orders = [];
  bool isLoading = true; // Indikator loading data

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Mengubah fungsi menjadi Future<void> agar bisa digunakan oleh RefreshIndicator
  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    final data = await DatabaseHelper.instance.getPendingPayments();
    
    setState(() {
      orders = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Verifikasi Pembayaran"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData, // Tombol manual refresh di AppBar
          )
        ],
      ),
      // Menggunakan RefreshIndicator agar halaman bisa ditarik ke bawah untuk memuat data baru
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
                            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                            SizedBox(height: 10),
                            Text(
                              "Tidak ada antrean pembayaran",
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: ListTile(
                          title: Text(
                            "Meja ${order['table_number']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          // Menampilkan Nomor Pesanan jika ada
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (order['order_number'] != null)
                                Text("No: ${order['order_number']}"),
                              Text(
                                "Total: Rp ${order['total']}",
                                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            onPressed: () async {
                              await DatabaseHelper.instance.verifyPayment(
                                order['id'],
                              );

                              await loadData();

                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  backgroundColor: Colors.green,
                                  content: Text("Pembayaran Berhasil"),
                                ),
                              );
                            },
                            child: const Text("VERIFIKASI"),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}