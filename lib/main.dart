import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/product/presentation/bloc/product_bloc.dart';
import 'features/product/presentation/bloc/product_event.dart';
import 'features/product/presentation/pages/product_detail_page.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'shared/widgets/main_shell.dart';

void main() {
  runApp(const BaligyaApp());
}

class BaligyaApp extends StatefulWidget {
  const BaligyaApp({super.key});

  @override
  State<BaligyaApp> createState() => _BaligyaAppState();
}

class _BaligyaAppState extends State<BaligyaApp> {
  late final ProductBloc _productBloc;

  @override
  void initState() {
    super.initState();
    _productBloc = ProductBloc()..add(const LoadProducts());
  }

  @override
  void dispose() {
    _productBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _productBloc,
      child: MaterialApp(
        title: 'Baligya POS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashPage(),
        onGenerateRoute: _routes,
      ),
    );
  }

  static Route<dynamic>? _routes(RouteSettings s) {
    switch (s.name) {
      case '/login':
        return _fade(const LoginPage());
      case '/':
      case '/dashboard':
        return _fade(const MainShell(initialIndex: 0));
      case '/pos':
        return _fade(const MainShell(initialIndex: 1));
      case '/sales':
        return _fade(const MainShell(initialIndex: 2));
      case '/products':
        return _fade(const MainShell(initialIndex: 3));
    }

    // /product/<id>
    final uri = Uri.tryParse(s.name ?? '');
    if (uri != null &&
        uri.pathSegments.length == 2 &&
        uri.pathSegments[0] == 'product') {
      final id = int.tryParse(uri.pathSegments[1]);
      if (id != null) {
        return MaterialPageRoute(
          settings: s,
          builder: (_) => ProductDetailPage(productId: id),
        );
      }
    }

    return null;
  }

  static PageRouteBuilder _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      );
}
