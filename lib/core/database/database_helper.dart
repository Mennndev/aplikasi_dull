import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/models/order_item_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('cafe_flow.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {

  // USERS
  await db.execute('''
CREATE TABLE users(
id INTEGER PRIMARY KEY AUTOINCREMENT,
username TEXT,
password TEXT,
role TEXT
)
''');

  // MENU
  await db.execute('''
CREATE TABLE menus(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT,
price INTEGER,
category TEXT,
is_active INTEGER
)
''');

  // ORDER
  await db.execute('''
CREATE TABLE orders(
id INTEGER PRIMARY KEY AUTOINCREMENT,
order_number TEXT,
table_number TEXT,
total INTEGER,
status TEXT,
created_at TEXT
)
''');

  // ORDER ITEM
  await db.execute('''
CREATE TABLE order_items(
id INTEGER PRIMARY KEY AUTOINCREMENT,
order_id INTEGER,
menu_id INTEGER,
menu_name TEXT,
qty INTEGER,
price INTEGER,
subtotal INTEGER
)
''');

  // USER DEFAULT
  await db.insert('users',{
    'username':'owner',
    'password':'owner123',
    'role':'owner'
  });

  await db.insert('users',{
    'username':'kasir',
    'password':'kasir123',
    'role':'kasir'
  });

  await db.insert('users',{
    'username':'dapur',
    'password':'dapur123',
    'role':'dapur'
  });

  // SAMPLE MENU
  await db.insert('menus',{
    'name':'Espresso',
    'price':15000,
    'category':'Minuman',
    'is_active':1
  });

  await db.insert('menus',{
    'name':'Cappuccino',
    'price':22000,
    'category':'Minuman',
    'is_active':1
  });

  await db.insert('menus',{
    'name':'Nasi Goreng Kampung',
    'price':25000,
    'category':'Makanan',
    'is_active':1
  });

  await db.insert('menus',{
    'name':'Cheese Cake',
    'price':30000,
    'category':'Dessert',
    'is_active':1
  });
}

  Future<Map<String, dynamic>?> login(
      String username,
      String password) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username=? AND password=?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  Future<List<Map<String,dynamic>>>
getMenus() async {

  final db = await database;

  return db.query(
    'menus',
    where: 'is_active=1',
  );
}

Future<int> createOrder({
  required String tableNumber,
  required int total,
}) async {

  final db = await database;

  String orderNumber =
      await generateOrderNumber();

  return await db.insert(
    'orders',
    {
      'order_number': orderNumber,
      'table_number': tableNumber,
      'total': total,
      'status':'pending_payment',
      'created_at': DateTime.now().toString(),
    },
  );
  
}

Future<void> createOrderItem({
  required int orderId,
  required OrderItemModel item,
}) async {

  final db = await database;

  await db.insert(
    'order_items',
    {
      'order_id':orderId,
      'menu_id':item.menuId,
      'menu_name':item.menuName,
      'qty':item.qty,
      'price':item.price,
      'subtotal':item.subtotal
    },
  );
}

Future<List<Map<String,dynamic>>>
getPendingPayments() async {

  final db = await database;

  return await db.query(
    'orders',
    where: 'status IN (?,?)',
    whereArgs: [
      'pending_payment',
      'paid',
    ],
    orderBy: '''
      CASE status
        WHEN 'pending_payment' THEN 0
        ELSE 1
      END, id DESC
    ''',
  );
}

Future<void> verifyPayment(
  int orderId,
) async {

  final db = await database;

  await db.update(
    'orders',
    {
      'status':'paid'
    },
    where:'id=?',
    whereArgs:[orderId],
  );
}

Future<List<Map<String,dynamic>>>
getKitchenQueue() async {

  final db = await database;

  return await db.query(
    'orders',
    where:'status=?',
    whereArgs:['paid'],
    orderBy:'id DESC',
  );
}

Future<void> startCooking(
  int orderId,
) async {

  final db = await database;

  await db.update(
    'orders',
    {
      'status':'cooking'
    },
    where:'id=?',
    whereArgs:[orderId],
  );
}

Future<void> finishCooking(
  int orderId,
) async {

  final db = await database;

  await db.update(
    'orders',
    {
      'status':'completed'
    },
    where:'id=?',
    whereArgs:[orderId],
  );
}

Future<List<Map<String,dynamic>>>
getCookingOrders() async {

  final db = await database;

  return await db.query(
    'orders',
    where:'status=?',
    whereArgs:['cooking'],
  );
}

Future<List<Map<String,dynamic>>> getAllMenus() async {

  final db = await database;

  return await db.query(
    'menus',
    orderBy: 'name ASC',
  );
}

Future<int> addMenu({
  required String name,
  required int price,
  required String category,
}) async {

  final db = await database;

  return await db.insert(
    'menus',
    {
      'name':name,
      'price':price,
      'category':category,
      'is_active':1,
    },
  );
}

Future<void> updateMenu({
  required int id,
  required String name,
  required int price,
  required String category,
}) async {

  final db = await database;

  await db.update(
    'menus',
    {
      'name':name,
      'price':price,
      'category':category,
    },
    where:'id=?',
    whereArgs:[id],
  );
}

Future<void> deleteMenu(
  int id,
) async {

  final db = await database;

  await db.delete(
    'menus',
    where:'id=?',
    whereArgs:[id],
  );
}

Future<List<Map<String,dynamic>>>
getOrdersByStatus(
String status,
) async {

 final db = await database;

 return await db.query(
   'orders',
   where:'status=?',
   whereArgs:[status],
 );
}

Future<int> getTotalRevenue() async {

  final db = await database;

  final result = await db.rawQuery('''
    SELECT SUM(total) totalRevenue
    FROM orders
    WHERE status='completed'
  ''');

  return result.first['totalRevenue'] == null
      ? 0
      : result.first['totalRevenue'] as int;
}

Future<List<Map<String,dynamic>>>
getBestSellingProducts() async {

 final db = await database;

 return await db.rawQuery(
 '''
 SELECT
 menu_name,
 SUM(qty) total_sold

 FROM order_items

 GROUP BY menu_name

 ORDER BY total_sold DESC

 LIMIT 10
 '''
 );
}

Future<String> generateOrderNumber() async {

  final db = await database;

  final result =
      await db.rawQuery(
    '''
SELECT COUNT(*) total
FROM orders
''',
  );

  int total =
      Sqflite.firstIntValue(
        result,
      ) ??
      0;

  total++;

  String date =
      DateTime.now()
          .toString()
          .substring(0,10)
          .replaceAll('-', '');

  return
      "CF-$date-${total.toString().padLeft(3,'0')}";
}





Future<int> getTotalOrders() async {
  final db = await database;

  final result = await db.rawQuery('''
  SELECT COUNT(*) total
  FROM orders
  ''');

  return Sqflite.firstIntValue(result) ?? 0;
}

Future<int> getCompletedOrders() async {
  final db = await database;

  final result = await db.rawQuery('''
  SELECT COUNT(*) total
  FROM orders
  WHERE status='completed'
  ''');

  return Sqflite.firstIntValue(result) ?? 0;
}

Future close() async {

  final db = await instance.database;

  db.close();
}

Future<void> deleteOrder(
  int id,
) async {

  final db = await database;

  await db.delete(
    'orders',
    where:'id=?',
    whereArgs:[id],
  );
}

Future<List<Map<String,dynamic>>>
getOrderItems(
int orderId,
) async {

  final db = await database;

  return await db.query(
    'order_items',
    where:'order_id=?',
    whereArgs:[orderId],
  );
}

Future<void> _onUpgrade(
Database db,
int oldVersion,
int newVersion,
) async {

 if(oldVersion < 2){

   await db.execute('''
   ALTER TABLE orders
   ADD COLUMN order_number TEXT
   ''');

 }
}
}