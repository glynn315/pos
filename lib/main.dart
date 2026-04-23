import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'injection.dart';

import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';

import 'features/product/presentation/bloc/product_bloc.dart';
import 'features/product/presentation/bloc/product_event.dart';
import 'features/product/presentation/pages/product_detail_page.dart';

import 'features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'features/sales/presentation/cubit/sales_cubit.dart';
import 'features/pos/presentation/cubit/pos_cubit.dart';
import 'features/category/presentation/cubit/category_cubit.dart';
import 'features/expense/presentation/cubit/expense_cubit.dart';
import 'features/employee/presentation/cubit/employee_cubit.dart';
import 'features/inventory/presentation/cubit/inventory_cubit.dart';

import 'features/category/presentation/pages/category_page.dart';
import 'features/expense/presentation/pages/expense_page.dart';
import 'features/employee/presentation/pages/employee_page.dart';
import 'features/inventory/presentation/pages/inventory_page.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'shared/widgets/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const BaligyaApp());
}

class BaligyaApp extends StatelessWidget {
  const BaligyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => sl<AuthCubit>(),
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
        return _fade(_shellWithProviders(initialIndex: 0));

      case '/pos':
        return _fade(_shellWithProviders(initialIndex: 1));

      case '/sales':
        return _fade(_shellWithProviders(initialIndex: 2));

      case '/products':
        return _fade(_shellWithProviders(initialIndex: 3));

      case '/categories':
        return _fade(BlocProvider<CategoryCubit>(
          create: (_) => sl<CategoryCubit>()..loadCategories(),
          child: const CategoryPage(),
        ));

      case '/employees':
        return _fade(BlocProvider<EmployeeCubit>(
          create: (_) => sl<EmployeeCubit>()..loadEmployees(),
          child: const EmployeePage(),
        ));

      case '/expenses':
        return _fade(BlocProvider<ExpenseCubit>(
          create: (_) => sl<ExpenseCubit>()..loadExpenses(),
          child: const ExpensePage(),
        ));

      case '/inventory':
        return _fade(BlocProvider<InventoryCubit>(
          create: (_) => sl<InventoryCubit>()..loadLogs(),
          child: const InventoryPage(),
        ));
    }

    final uri = Uri.tryParse(s.name ?? '');
    if (uri != null &&
        uri.pathSegments.length == 2 &&
        uri.pathSegments[0] == 'product') {
      final id = int.tryParse(uri.pathSegments[1]);
      if (id != null) {
        return MaterialPageRoute(
          settings: s,
          builder: (_) => BlocProvider<ProductBloc>(
            create: (_) => sl<ProductBloc>()..add(const LoadProducts()),
            child: ProductDetailPage(productId: id),
          ),
        );
      }
    }

    return null;
  }

  static Widget _shellWithProviders({required int initialIndex}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductBloc>(
          create: (_) => sl<ProductBloc>()..add(const LoadProducts()),
        ),
        BlocProvider<DashboardCubit>(
          create: (_) => sl<DashboardCubit>()..loadSummary(),
        ),
        BlocProvider<SalesCubit>(
          create: (_) => sl<SalesCubit>(),
        ),
        BlocProvider<PosCubit>(
          create: (_) => sl<PosCubit>(),
        ),
      ],
      child: MainShell(initialIndex: initialIndex),
    );
  }

  static PageRouteBuilder _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, anim, secondaryAnimation, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      );
}

class AuthGuard extends StatefulWidget {
  final Widget child;
  const AuthGuard({super.key, required this.child});

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
        }
      },
      child: widget.child,
    );
  }
}
