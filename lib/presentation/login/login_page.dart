import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../kasir/kasir_dashboard.dart';
import '../owner/owner_dashboard.dart';
import '../dapur/dapur_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState
    extends State<LoginPage> {

  final usernameController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 350,
          child: Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(20),
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [

                  const Icon(
                    Icons.coffee,
                    size: 80,
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  const Text(
                    "Cafe Flow",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  TextField(
                    controller:
                        usernameController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          "Username",
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  TextField(
                    controller:
                        passwordController,
                    obscureText: true,
                    decoration:
                        const InputDecoration(
                      labelText:
                          "Password",
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  SizedBox(
                    width:
                        double.infinity,
                    child:
                        ElevatedButton(
                      onPressed:
                          login,
                      child:
                          const Text(
                        "LOGIN",
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void login() async {
    final auth =
        context.read<AuthProvider>();

    bool success =
        await auth.login(
      usernameController.text,
      passwordController.text,
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Login gagal",
          ),
        ),
      );
      return;
    }

    switch (auth.role) {
      case 'owner':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const OwnerDashboard(),
          ),
        );
        break;

      case 'kasir':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const KasirDashboard(),
          ),
        );
        break;

      case 'dapur':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const DapurDashboard(),
          ),
        );
        break;
    }
  }
}