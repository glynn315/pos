import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _repository;

  ProductBloc(this._repository) : super(const ProductInitial()) {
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
      final products = await _repository.getProducts();
      emit(ProductLoaded(List.unmodifiable(products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onAddProduct(
    AddProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    try {
      await _repository.addProduct(Product(
        id: 0,
        name: event.name,
        price: event.price,
        stock: event.stock,
        categoryId: event.categoryId,
        sku: event.sku,
        description: event.description,
      ));
      final products = await _repository.getProducts();
      emit(ProductLoaded(List.unmodifiable(products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onUpdateProduct(
    UpdateProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    try {
      await _repository.updateProduct(event.product);
      final products = await _repository.getProducts();
      emit(ProductLoaded(List.unmodifiable(products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(
    DeleteProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    try {
      await _repository.deleteProduct(event.id);
      final products = await _repository.getProducts();
      emit(ProductLoaded(List.unmodifiable(products)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}
