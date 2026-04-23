import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories();
  Future<Category> addCategory(String name);
  Future<Category> updateCategory(Category category);
  Future<void> deleteCategory(int id);
}
