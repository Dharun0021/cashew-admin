import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/session_guard.dart';
import 'core/services/token_store.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/category_provider.dart';
import 'providers/product_provider.dart';
import 'providers/order_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/offer_provider.dart';
import 'providers/combo_provider.dart';
import 'providers/deal_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TokenStore.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => OfferProvider()),
        ChangeNotifierProvider(create: (_) => ComboProvider()),
        ChangeNotifierProvider(create: (_) => DealProvider()),
      ],
      child: MaterialApp(
        navigatorKey: SessionGuard.navigatorKey,
        title: 'Cashew Admin Portal',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute:
            TokenStore.isAuthenticated ? AppRoutes.dashboard : AppRoutes.login,
        routes: AppRoutes.routes,
      ),
    );
  }
}
