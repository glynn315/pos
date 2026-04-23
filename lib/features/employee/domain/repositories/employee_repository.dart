import '../entities/employee.dart';

abstract class EmployeeRepository {
  Future<List<Employee>> getEmployees();
  Future<Employee> addEmployee({required String name, required String email, required String role, required String password});
  Future<Employee> updateEmployee(Employee employee);
  Future<void> deleteEmployee(int id);
}
