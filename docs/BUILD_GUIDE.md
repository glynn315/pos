# POS App — Build Guide

Step-by-step guide covering how this app was built, how navigation works, and
how to navigate between pages including navigation by ID.

---

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Project Setup](#2-project-setup)
3. [Add Dependencies](#3-add-dependencies)
4. [Folder Structure](#4-folder-structure)
5. [Layer 1 — Domain](#5-layer-1--domain)
6. [Layer 2 — Mock Data](#6-layer-2--mock-data)
7. [Layer 3 — Data](#7-layer-3--data)
8. [Layer 4 — Bloc (State Management)](#8-layer-4--bloc-state-management)
9. [Layer 5 — UI Pages](#9-layer-5--ui-pages)
10. [Navigation — Named Routes](#10-navigation--named-routes)
11. [Navigation — Between Tabs (Bottom Nav)](#11-navigation--between-tabs-bottom-nav)
12. [Navigation — By ID (Dynamic Routes)](#12-navigation--by-id-dynamic-routes)
13. [Running the App](#13-running-the-app)
14. [Adding a New Feature Module](#14-adding-a-new-feature-module)

---

## 1. Prerequisites

| Tool | Version |
|------|---------|
| Flutter SDK | ≥ 3.10 |
| Dart SDK | ≥ 3.0 |
| IDE | VS Code or Android Studio |

Verify your setup:

```bash
flutter doctor
```

---

## 2. Project Setup

```bash
flutter create pos
cd pos
```

---

## 3. Add Dependencies

Edit `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_bloc: ^9.1.0   # state management
  equatable: ^2.0.5       # value equality for entities and states
```

Install:

```bash
flutter pub get
```

---

## 4. Folder Structure

```
lib/
├── core/
│   ├── errors/
│   │   └── failures.dart          # Failure base classes
│   └── routes/
│       └── app_routes.dart        # Route name constants + ID helper
│
├── shared/
│   └── widgets/
│       └── main_shell.dart        # Bottom-nav shell (IndexedStack)
│
├── features/
│   ├── dashboard/
│   │   └── presentation/
│   │       └── pages/
│   │           └── dashboard_page.dart
│   │
│   └── product/
│       ├── domain/
│       │   ├── entities/
│       │   │   └── product.dart          # Pure entity
│       │   ├── repositories/
│       │   │   └── product_repository.dart  # Abstract interface
│       │   └── usecases/
│       │       ├── get_products.dart
│       │       ├── add_product.dart
│       │       ├── update_product.dart
│       │       └── delete_product.dart
│       │
│       ├── mock/
│       │   └── product_mock.dart         # Sample data
│       │
│       ├── data/
│       │   ├── models/
│       │   │   └── product_model.dart    # JSON-ready model
│       │   ├── datasources/
│       │   │   └── product_local_datasource.dart
│       │   └── repositories/
│       │       └── product_repository_impl.dart
│       │
│       └── presentation/
│           ├── bloc/
│           │   ├── product_bloc.dart
│           │   ├── product_event.dart
│           │   └── product_state.dart
│           └── pages/
│               ├── product_page.dart
│               └── product_detail_page.dart
│
├── injection.dart   # DI placeholder (wire get_it here later)
└── main.dart
```

---

## 5. Layer 1 — Domain

The domain layer has **no Flutter or framework imports**. It is pure Dart.

### Entity

`lib/features/product/domain/entities/product.dart`

```dart
import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String name;
  final double price;

  const Product({required this.id, required this.name, required this.price});

  Product copyWith({int? id, String? name, double? price}) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    price: price ?? this.price,
  );

  @override
  List<Object?> get props => [id, name, price];
}
```

Key points:
- `Equatable` gives `==` and `hashCode` for free based on `props`
- `copyWith` is used in `UpdateProduct` event handling

### Repository Interface

`lib/features/product/domain/repositories/product_repository.dart`

```dart
abstract class ProductRepository {
  Future<List<Product>> getProducts();
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(int id);
}
```

This is a contract. The UI and Bloc never depend on the implementation — only this
interface. Swap implementations without touching the Bloc.

### Use Cases (placeholder)

One class per action. Each depends only on the abstract `ProductRepository`.

```dart
class GetProducts {
  final ProductRepository repository;
  GetProducts(this.repository);
  Future<List<Product>> call() => repository.getProducts();
}
```

---

## 6. Layer 2 — Mock Data

`lib/features/product/mock/product_mock.dart`

```dart
class ProductMock {
  static const List<Product> products = [
    Product(id: 1, name: 'Coke',  price: 25),
    Product(id: 2, name: 'Pepsi', price: 25),
    Product(id: 3, name: 'Bread', price: 30),
  ];
}
```

This is the only place that changes when you add more seed data.

---

## 7. Layer 3 — Data

### Model

`lib/features/product/data/models/product_model.dart`

Extends `Product` with JSON serialization. Ready for API integration:

```dart
class ProductModel extends Product {
  const ProductModel({required super.id, required super.name, required super.price});

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id:    json['id']    as int,
    name:  json['name']  as String,
    price: (json['price'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price};
}
```

### Repository Implementation

`lib/features/product/data/repositories/product_repository_impl.dart`

```dart
class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDataSource localDataSource;
  ProductRepositoryImpl(this.localDataSource);

  @override
  Future<List<Product>> getProducts() => localDataSource.getProducts();

  @override Future<void> addProduct(Product p) async { /* TODO: API call */ }
  @override Future<void> updateProduct(Product p) async { /* TODO: API call */ }
  @override Future<void> deleteProduct(int id) async { /* TODO: API call */ }
}
```

When the Laravel API is ready:
1. Add a `ProductRemoteDataSource` that uses Dio
2. Replace `localDataSource.getProducts()` with `remoteDataSource.getProducts()`
3. The Bloc and UI are untouched

---

## 8. Layer 4 — Bloc (State Management)

### Events

```dart
// product_event.dart
abstract class ProductEvent extends Equatable { ... }

class LoadProducts   extends ProductEvent { const LoadProducts(); }
class AddProduct     extends ProductEvent { final String name; final double price; ... }
class UpdateProduct  extends ProductEvent { final Product product; ... }
class DeleteProduct  extends ProductEvent { final int id; ... }
```

### States

```dart
// product_state.dart
abstract class ProductState extends Equatable { ... }

class ProductInitial extends ProductState { ... }
class ProductLoading extends ProductState { ... }
class ProductLoaded  extends ProductState { final List<Product> products; ... }
class ProductError   extends ProductState { final String message; ... }
```

### Bloc

```dart
// product_bloc.dart
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final List<Product> _products = [];
  int _nextId = 4; // increments on each AddProduct

  ProductBloc() : super(const ProductInitial()) {
    on<LoadProducts>  (_onLoadProducts);
    on<AddProduct>    (_onAddProduct);
    on<UpdateProduct> (_onUpdateProduct);
    on<DeleteProduct> (_onDeleteProduct);
  }
  ...
}
```

**Rules:**
- UI never modifies `_products` directly
- Every handler emits a new `ProductLoaded` with a fresh unmodifiable list
- `BlocBuilder` rebuilds the UI automatically on each emission

---

## 9. Layer 5 — UI Pages

### ProductPage

- Uses `BlocBuilder<ProductBloc, ProductState>`
- Renders a `ListView` of product cards
- FloatingActionButton → opens `_ProductDialog` → dispatches `AddProduct`
- Edit icon / row tap → `Navigator.pushNamed(context, AppRoutes.productDetail(id))`
- Delete icon → confirmation dialog → dispatches `DeleteProduct`

### DashboardPage

- Uses `BlocBuilder` on the same shared `ProductBloc`
- Shows stat cards: total count, total value, average price
- Lists all products; tapping one navigates to `ProductDetailPage` by ID

### ProductDetailPage

- Receives `productId` as a constructor parameter
- Uses `BlocBuilder` to find the product by ID in the current state
- Edit button → inline dialog → dispatches `UpdateProduct`
- Delete button → confirmation → dispatches `DeleteProduct` → `Navigator.pop()` twice

---

## 10. Navigation — Named Routes

All route names live in one file:

`lib/core/routes/app_routes.dart`

```dart
class AppRoutes {
  static const String home      = '/';
  static const String dashboard = '/dashboard';
  static const String products  = '/products';

  // Generates a dynamic path like '/product/3'
  static String productDetail(int id) => '/product/$id';
}
```

Routes are resolved in `main.dart` via `onGenerateRoute`:

```dart
MaterialApp(
  initialRoute: AppRoutes.home,
  onGenerateRoute: _generateRoute,
)

static Route<dynamic>? _generateRoute(RouteSettings settings) {
  final name = settings.name ?? '';

  if (name == AppRoutes.home || name == AppRoutes.dashboard) {
    return MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 0));
  }
  if (name == AppRoutes.products) {
    return MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 1));
  }

  // Dynamic: /product/3
  final uri = Uri.tryParse(name);
  if (uri != null && uri.pathSegments.length == 2 && uri.pathSegments[0] == 'product') {
    final id = int.tryParse(uri.pathSegments[1]);
    if (id != null) {
      return MaterialPageRoute(builder: (_) => ProductDetailPage(productId: id));
    }
  }

  return MaterialPageRoute(builder: (_) => const MainShell());
}
```

---

## 11. Navigation — Between Tabs (Bottom Nav)

`lib/shared/widgets/main_shell.dart`

The shell manages the active tab index. Pages are kept alive with `IndexedStack`
— switching tabs does **not** rebuild or re-fetch data.

```dart
class MainShell extends StatefulWidget {
  final int initialIndex; // 0 = Dashboard, 1 = Products
  ...
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  static const _pages = <Widget>[DashboardPage(), ProductPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Products'),
        ],
      ),
    );
  }
}
```

### Switching tabs programmatically

To jump to the Products tab from any widget inside the shell, navigate with:

```dart
Navigator.pushReplacementNamed(context, AppRoutes.products);
```

Or if you have a reference to the `MainShell`'s state (e.g. via a callback), call
`setState` directly. For deep navigation (dashboard → products tab), the named
route approach is simpler.

---

## 12. Navigation — By ID (Dynamic Routes)

### Push to a detail page

```dart
// From any widget that has BuildContext
Navigator.pushNamed(context, AppRoutes.productDetail(product.id));
// resolves to e.g. '/product/3'
```

### Receive the ID

```dart
class ProductDetailPage extends StatelessWidget {
  final int productId; // received from the route

  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state is ProductLoaded) {
            final matches = state.products.where((p) => p.id == productId);
            if (matches.isEmpty) return const Text('Not found');
            return _DetailBody(product: matches.first);
          }
          return const CircularProgressIndicator();
        },
      ),
    );
  }
}
```

### Route parsing in onGenerateRoute

```dart
// Incoming name: '/product/3'
final uri = Uri.tryParse(name);          // pathSegments = ['product', '3']
final id  = int.tryParse(uri.pathSegments[1]); // id = 3
return MaterialPageRoute(
  builder: (_) => ProductDetailPage(productId: id),
);
```

### Go back

```dart
Navigator.pop(context);           // go back one screen
Navigator.pop(context);           // go back again (e.g. after closing a dialog + the page)
Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home)); // go all the way back
```

---

## 13. Running the App

```bash
flutter run                    # default device
flutter run -d chrome          # web
flutter run -d windows         # Windows desktop
```

Hot reload: `r`  
Hot restart: `R`  
Quit: `q`

---

## 14. Adding a New Feature Module

To add e.g. an **Order** module:

1. Create the folder:
   ```
   lib/features/order/
     domain/entities/order.dart
     domain/repositories/order_repository.dart
     domain/usecases/...
     data/models/order_model.dart
     data/datasources/...
     data/repositories/order_repository_impl.dart
     mock/order_mock.dart
     presentation/bloc/order_bloc.dart
     presentation/bloc/order_event.dart
     presentation/bloc/order_state.dart
     presentation/pages/order_page.dart
   ```

2. Add route constants in `app_routes.dart`:
   ```dart
   static const String orders = '/orders';
   static String orderDetail(int id) => '/order/$id';
   ```

3. Register the route in `main.dart` → `_generateRoute`.

4. Add a new `BottomNavigationBarItem` in `main_shell.dart` and include
   `OrderPage()` in the `_pages` list.

5. Provide `OrderBloc` in `main.dart` alongside `ProductBloc` using
   `MultiBlocProvider`:
   ```dart
   MultiBlocProvider(
     providers: [
       BlocProvider(create: (_) => ProductBloc()..add(const LoadProducts())),
       BlocProvider(create: (_) => OrderBloc()..add(const LoadOrders())),
     ],
     child: MaterialApp(...),
   )
   ```

---

## API Integration Checklist (future)

When the Laravel backend is ready:

- [ ] Add `dio` to `pubspec.yaml`
- [ ] Create `ProductRemoteDataSource` (Dio-based)
- [ ] Replace `localDataSource` calls in `ProductRepositoryImpl` with remote calls
- [ ] Wire everything in `injection.dart` using `get_it`
- [ ] No changes needed to Bloc, Domain, or UI layers
