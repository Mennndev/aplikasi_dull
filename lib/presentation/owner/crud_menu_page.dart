import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';

class CrudMenuPage extends StatefulWidget {
  const CrudMenuPage({super.key});

  @override
  State<CrudMenuPage> createState() =>
      _CrudMenuPageState();
}

class _CrudMenuPageState
    extends State<CrudMenuPage> {

  List menus = [];

  @override
  void initState() {
    super.initState();
    loadMenus();
  }

  Future loadMenus() async {

    menus =
    await DatabaseHelper.instance
        .getAllMenus();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          "Kelola Menu",
        ),
      ),

      floatingActionButton:
      FloatingActionButton(

        onPressed: () {
          showAddMenuDialog();
        },

        child:
        const Icon(Icons.add),
      ),

      body: ListView.builder(

        itemCount: menus.length,

        itemBuilder: (_, index) {

          final menu =
          menus[index];

          return Card(

            child: ListTile(

              title:
              Text(menu['name']),

              subtitle:
              Text(
                "Rp ${menu['price']}",
              ),

              trailing: Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [

                  IconButton(
                    icon:
                    const Icon(Icons.edit),
                    onPressed: () {},
                  ),

                  IconButton(
                    icon:
                    const Icon(Icons.delete),
                    onPressed: () async {

                      await DatabaseHelper
                          .instance
                          .deleteMenu(
                        menu['id'],
                      );

                      loadMenus();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void showAddMenuDialog() {
    final name =
    TextEditingController();

    final price =
    TextEditingController();

    showDialog(
      context: context,
      builder: (_) {

        return AlertDialog(

          title:
          const Text(
            "Tambah Menu",
          ),

          content:
          Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [

              TextField(
                controller: name,
                decoration:
                const InputDecoration(
                  labelText:
                  "Nama Menu",
                ),
              ),

              TextField(
                controller: price,
                keyboardType:
                TextInputType.number,
                decoration:
                const InputDecoration(
                  labelText:
                  "Harga",
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () async {

                await DatabaseHelper
                    .instance
                    .addMenu(
                  name: name.text,
                  price: int.parse(
                    price.text,
                  ),
                  category:
                  "Makanan",
                );

                if(!mounted)return;

                Navigator.pop(context);

                loadMenus();
              },
              child:
              const Text(
                "Simpan",
              ),
            )
          ],
        );
      },
    );
  }
}