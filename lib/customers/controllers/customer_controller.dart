import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/customer.dart';
import 'package:samhori_account_app/customers/repositories/customer_repository.dart';

class CustomerController extends GetxController {
  final CustomerRepository _repository = CustomerRepository();
  final customers = <Customer>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  List<Customer> get filteredCustomers {
    if (searchQuery.value.isEmpty) return customers;
    return customers
        .where((c) => c.name.contains(searchQuery.value))
        .toList();
  }

  @override
  void onInit() {
    loadCustomers();
    super.onInit();
  }

  Future<void> loadCustomers() async {
    isLoading.value = true;
    try {
      customers.value = await _repository.getAll();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCustomer(Customer customer) async {
    await _repository.insert(customer);
    await loadCustomers();
  }

  Future<void> updateCustomer(Customer customer) async {
    await _repository.update(customer);
    await loadCustomers();
  }

  Future<void> deleteCustomer(int id) async {
    await _repository.delete(id);
    await loadCustomers();
  }
}
