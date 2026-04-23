import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/employee_repository.dart';
import 'employee_state.dart';

class EmployeeCubit extends Cubit<EmployeeState> {
  final EmployeeRepository _repository;

  EmployeeCubit(this._repository) : super(const EmployeeInitial());

  Future<void> loadEmployees() async {
    emit(const EmployeeLoading());
    try {
      final employees = await _repository.getEmployees();
      emit(EmployeeLoaded(employees));
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> addEmployee({
    required String name,
    required String email,
    required String role,
    required String password,
  }) async {
    emit(const EmployeeLoading());
    try {
      await _repository.addEmployee(name: name, email: email, role: role, password: password);
      await loadEmployees();
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> deleteEmployee(int id) async {
    emit(const EmployeeLoading());
    try {
      await _repository.deleteEmployee(id);
      await loadEmployees();
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }
}
