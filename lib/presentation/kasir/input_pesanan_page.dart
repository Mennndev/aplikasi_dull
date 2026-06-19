import 'package:flutter/material.dart';
import 'package:kedai_dull/core/database/database_helper.dart';
import 'package:kedai_dull/core/data/models/order_item_model.dart';
import 'package:kedai_dull/providers/order_provider.dart';
import 'package:provider/provider.dart';

class InputPesananPage extends StatefulWidget {
  const InputPesananPage({super.key});

  @override
  State<InputPesananPage> createState() =>
      _InputPesananPageState();
}

class _InputPesananPageState
    extends State<InputPesananPage> {

  List menus = [];

  final mejaController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadMenu();
  }

  Future<void> loadMenu() async {
    menus =
        await DatabaseHelper.instance
            .getMenus();

    setState(() {});
  }

  @override
  void dispose() {
    mejaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final orderProvider =
        context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          "Input Pesanan",
        ),
      ),

      body: Column(
        children: [

          /// NOMOR MEJA
          Padding(
            padding:
                const EdgeInsets.all(12),
            child: TextField(
              controller:
                  mejaController,
              decoration:
                  const InputDecoration(
                labelText:
                    "Nomor Meja",
                border:
                    OutlineInputBorder(),
                prefixIcon:
                    Icon(Icons.table_restaurant),
              ),
            ),
          ),

          /// LIST MENU
          Expanded(
            flex: 2,
            child: ListView.builder(
              itemCount:
                  menus.length,
              itemBuilder:
                  (_, index) {

                final menu =
                    menus[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),

                  child: ListTile(
                    title:
                        Text(
                      menu['name'],
                    ),

                    subtitle:
                        Text(
                      "Rp ${menu['price']}",
                    ),

                    trailing:
                        IconButton(
                      icon:
                          const Icon(
                        Icons.add_circle,
                        color:
                            Colors.green,
                      ),

                      onPressed: () {

                        orderProvider
                            .addItem(
                          OrderItemModel(
                            menuId:
                                menu['id'],

                            menuName:
                                menu['name'],

                            qty: 1,

                            price:
                                menu['price'],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(),

          /// KERANJANG
          Expanded(
            flex: 1,
            child: Column(
              children: [

                const Text(
                  "Keranjang",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                Expanded(
                  child:
                      ListView.builder(
                    itemCount:
                        orderProvider
                            .cart
                            .length,

                    itemBuilder:
                        (_, index) {

                      final item =
                          orderProvider
                              .cart[index];

                      return ListTile(
                        title:
                            Text(
                          item.menuName,
                        ),

                        subtitle:
                            Text(
                          "${item.qty} x Rp ${item.price}",
                        ),

                        trailing:
                            IconButton(
                          icon:
                              const Icon(
                            Icons.delete,
                            color:
                                Colors.red,
                          ),

                          onPressed: () {

                            orderProvider
                                .removeItem(
                              index,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding:
                const EdgeInsets.all(
                    16),

            decoration:
                BoxDecoration(
              color:
                  Colors.grey.shade100,
            ),

            child: Column(
              children: [

                Text(
                  "Total : Rp ${orderProvider.total}",
                  style:
                      const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 10,
                ),

                SizedBox(
                  width:
                      double.infinity,
                  child:
                      ElevatedButton(
                    onPressed:
                        () async {

                      if (mejaController
                          .text
                          .isEmpty) {

                        ScaffoldMessenger.of(
                                context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Nomor meja wajib diisi",
                            ),
                          ),
                        );

                        return;
                      }

                      final provider =
                          context.read<
                              OrderProvider>();

                      if (provider
                          .cart
                          .isEmpty) {

                        ScaffoldMessenger.of(
                                context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Keranjang masih kosong",
                            ),
                          ),
                        );

                        return;
                      }

                      final orderId =
                          await DatabaseHelper
                              .instance
                              .createOrder(
                        tableNumber:
                            mejaController
                                .text,
                        total: provider
                            .total,
                      );

                      for (var item
                          in provider
                              .cart) {

                        await DatabaseHelper
                            .instance
                            .createOrderItem(
                          orderId:
                              orderId,
                          item: item,
                        );
                      }

                      provider.clear();

                      mejaController
                          .clear();

                      if (!mounted)
                        return;

                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(
                        const SnackBar(
                          backgroundColor:
                              Colors.green,
                          content: Text(
                            "Pesanan berhasil dibuat",
                          ),
                        ),
                      );
                    },

                    child:
                        const Text(
                      "SIMPAN PESANAN",
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}