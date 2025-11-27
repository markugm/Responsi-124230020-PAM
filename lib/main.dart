import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/resto_controller.dart';
import 'models/resto_model.dart';
import 'models/user_model.dart';
import 'views/login.dart';
import 'views/resto_list.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Init Hive
  await Hive.initFlutter();

  // 2. Register Adapters
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(RestoAdapter());

  // 3. Open Boxes
  await Hive.openBox<User>('users');
  await Hive.openBox<Resto>('favorites');

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthController()..checkLoginStatus(),
        ),
        ChangeNotifierProvider(create: (_) => RestoController()),
      ],
      child: MaterialApp(
        title: 'Restorant List',
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          // Agar tampilan bagus [cite: 53]
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        home: Consumer<AuthController>(
          builder: (context, auth, child) {
            // Redirect logic: Kalau login tampil List, kalau tidak Login Page
            return auth.isLoggedIn
                ? RestoListView(endpoint: "list")
                : LoginView();
          },
        ),
      ),
    );
  }
}
