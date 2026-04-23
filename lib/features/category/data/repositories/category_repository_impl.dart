import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource _remoteDataSource;

  CategoryRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Category>> getCategories() => _remoteDataSource.getCategories();

  @override
  Future<Category> addCategory(String name) => _remoteDataSource.addCategory(name);

  @override
  Future<Category> updateCategory(Category category) =>
      _remoteDataSource.updateCategory(CategoryModel(id: category.id, name: category.name, productCount: category.productCount));

  @override
  Future<void> deleteCategory(int id) => _remoteDataSource.deleteCategory(id);
}
