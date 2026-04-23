import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../../mock/product_mock.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final List<Product> _products = [];
  int _nextId = 4;

  ProductBloc() : super(const ProductInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<AddProduct>(_onAddProduct);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    try {
      _products
        ..clear()
        ..addAll(ProductMock.products);
      emit(ProductLoaded(List.unmodifiable(_products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onAddProduct(
    AddProduct event,
    Emitter<ProductState> emit,
  ) async {
    try {
      _products.add(Product(id: _nextId++, name: event.name, price: event.price));
      emit(ProductLoaded(List.unmodifiable(_products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onUpdateProduct(
    UpdateProduct event,
    Emitter<ProductState> emit,
  ) async {
    try {
      final index = _products.indexWhere((p) => p.id == event.product.id);
      if (index != -1) _products[index] = event.product;
      emit(ProductLoaded(List.unmodifiable(_products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(
    DeleteProduct event,
    Emitter<ProductState> emit,
  ) async {
    try {
      _products.removeWhere((p) => p.id == event.id);
      emit(ProductLoaded(List.unmodifiable(_products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}
