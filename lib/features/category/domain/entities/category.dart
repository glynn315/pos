import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final int id;
  final String name;
  final int? productCount;

  const Category({
    required this.id,
    required this.name,
    this.productCount,
  });

  @override
  List<Object?> get props => [id, name, productCount];
}
