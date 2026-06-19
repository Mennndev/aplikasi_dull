import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../login/login_page.dart';

class CrudMenuPage extends StatefulWidget {
  const CrudMenuPage({super.key});

  @override
  State<CrudMenuPage> createState() => _CrudMenuPageState();
}

class _CrudMenuPageState extends State<CrudMenuPage> {
  List menus = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMenus();
  }

  Future<void> loadMenus() async {
    setState(() {
      isLoading = true;
    });

    final data = await DatabaseHelper.instance.getAllMenus();

    if (!mounted) return;
    setState(() {
      menus = data;
      isLoading = false;
    });
  }

  void _showForm(Map<String, dynamic>? menu) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final categoryController = TextEditingController();

    if (menu != null) {
      nameController.text = menu['name'];
      priceController.text = menu['price'].toString();
      categoryController.text = menu['category'];
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 16,
          left: 16,
          right: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              menu == null ? "Tambah Menu Baru" : "Ubah Data Menu",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nama Menu"),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Harga (Rp)"),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: "Kategori (Makanan / Minuman / Dessert)"),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty || priceController.text.isEmpty) {
                    return;
                  }

                  if (menu == null) {
                    await DatabaseHelper.instance.addMenu(
                      name: nameController.text,
                      price: int.parse(priceController.text),
                      category: categoryController.text,
                    );
                  } else {
                    await DatabaseHelper.instance.updateMenu(
                      id: menu['id'],
                      name: nameController.text,
                      price: int.parse(priceController.text),
                      category: categoryController.text,
                    );
                  }

                  if (!mounted) return;
                  Navigator.pop(context);
                  loadMenus();
                },
                child: Text(menu == null ? "SIMPAN" : "PERBARUI"),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Daftar Menu"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadMenus,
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : menus.isEmpty
              ? const Center(child: Text("Belum ada data menu."))
              : ListView.builder(
                  itemCount: menus.length,
                  itemBuilder: (context, index) {
                    final menu = menus[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: ListTile(
                        title: Text(menu['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Rp ${menu['price']} | Kategori: ${menu['category']}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _showForm(menu),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await DatabaseHelper.instance.deleteMenu(menu['id']);
                                loadMenus();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}