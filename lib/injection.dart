import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'core/api/api_client.dart';
import 'core/services/auth_storage_service.dart';

import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';

import 'features/product/data/datasources/product_remote_datasource.dart';
import 'features/product/data/repositories/product_repository_impl.dart';
import 'features/product/domain/repositories/product_repository.dart';
import 'features/product/presentation/bloc/product_bloc.dart';

import 'features/category/data/datasources/category_remote_datasource.dart';
import 'features/category/data/repositories/category_repository_impl.dart';
import 'features/category/domain/repositories/category_repository.dart';
import 'features/category/presentation/cubit/category_cubit.dart';

import 'features/sales/data/datasources/sales_remote_datasource.dart';
import 'features/sales/data/repositories/sales_repository_impl.dart';
import 'features/sales/domain/repositories/sales_repository.dart';
import 'features/sales/presentation/cubit/sales_cubit.dart';

import 'features/pos/presentation/cubit/pos_cubit.dart';

import 'features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'features/dashboard/presentation/cubit/dashboard_cubit.dart';

import 'features/expense/data/datasources/expense_remote_datasource.dart';
import 'features/expense/data/repositories/expense_repository_impl.dart';
import 'features/expense/domain/repositories/expense_repository.dart';
import 'features/expense/presentation/cubit/expense_cubit.dart';

import 'features/employee/data/datasources/employee_remote_datasource.dart';
import 'features/employee/data/repositories/employee_repository_impl.dart';
import 'features/employee/domain/repositories/employee_repository.dart';
import 'features/employee/presentation/cubit/employee_cubit.dart';

import 'features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'features/inventory/data/repositories/inventory_repository_impl.dart';
import 'features/inventory/domain/repositories/inventory_repository.dart';
import 'features/inventory/presentation/cubit/inventory_cubit.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  sl.registerLazySingleton<AuthStorageService>(() => AuthStorageService(sl()));
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl()));
  sl.registerLazySingleton<Dio>(() => sl<ApiClient>().dio);

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<Dio>(), sl<AuthStorageService>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );
  sl.registerFactory<AuthCubit>(() => AuthCubit(sl(), sl()));

  // Products
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl()),
  );
  sl.registerFactory<ProductBloc>(() => ProductBloc(sl()));

  // Categories
  sl.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(sl()),
  );
  sl.registerFactory<CategoryCubit>(() => CategoryCubit(sl()));

  // Sales
  sl.registerLazySingleton<SalesRemoteDataSource>(
    () => SalesRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<SalesRepository>(
    () => SalesRepositoryImpl(sl()),
  );
  sl.registerFactory<SalesCubit>(() => SalesCubit(sl()));

  // POS
  sl.registerFactory<PosCubit>(() => PosCubit(sl()));

  // Dashboard
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerFactory<DashboardCubit>(
    () => DashboardCubit(sl(), sl(), sl()),
  );

  // Expenses
  sl.registerLazySingleton<ExpenseRemoteDataSource>(
    () => ExpenseRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl()),
  );
  sl.registerFactory<ExpenseCubit>(() => ExpenseCubit(sl()));

  // Employees
  sl.registerLazySingleton<EmployeeRemoteDataSource>(
    () => EmployeeRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<EmployeeRepository>(
    () => EmployeeRepositoryImpl(sl()),
  );
  sl.registerFactory<EmployeeCubit>(() => EmployeeCubit(sl()));

  // Inventory
  sl.registerLazySingleton<InventoryRemoteDataSource>(
    () => InventoryRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(sl()),
  );
  sl.registerFactory<InventoryCubit>(() => InventoryCubit(sl()));
}
