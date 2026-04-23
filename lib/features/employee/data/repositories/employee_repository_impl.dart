import '../../domain/entities/employee.dart';
import '../../domain/repositories/employee_repository.dart';
import '../datasources/employee_remote_datasource.dart';
import '../models/employee_model.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final EmployeeRemoteDataSource _remoteDataSource;

  EmployeeRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Employee>> getEmployees() => _remoteDataSource.getEmployees();

  @override
  Future<Employee> addEmployee({
    required String name,
    required String email,
    required String role,
    required String password,
  }) =>
      _remoteDataSource.addEmployee({'name': name, 'email': email, 'role': role, 'password': password});

  @override
  Future<Employee> updateEmployee(Employee employee) =>
      _remoteDataSource.updateEmployee(EmployeeModel(id: employee.id, name: employee.name, email: employee.email, role: employee.role, isActive: employee.isActive));

  @override
  Future<void> deleteEmployee(int id) => _remoteDataSource.deleteEmployee(id);
}
