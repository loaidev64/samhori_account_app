import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:samhori_account_app/backup/controllers/backup_controller.dart';
import 'package:samhori_account_app/backup/services/notification_service.dart';
import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/core/services/telegram_service.dart';
import 'package:samhori_account_app/customers/bindings/customer_binding.dart';
import 'package:samhori_account_app/customers/controllers/attachment_controller.dart';
import 'package:samhori_account_app/customers/controllers/customer_controller.dart';
import 'package:samhori_account_app/customers/controllers/payment_controller.dart';
import 'package:samhori_account_app/customers/controllers/service_controller.dart';
import 'package:samhori_account_app/customers/controllers/service_cost_controller.dart';
import 'package:samhori_account_app/customers/views/customer_list_view.dart';
import 'package:samhori_account_app/materials/bindings/material_binding.dart';
import 'package:samhori_account_app/materials/controllers/material_controller.dart';
import 'package:samhori_account_app/materials/views/material_list_view.dart';
import 'package:samhori_account_app/sellers/bindings/seller_binding.dart';
import 'package:samhori_account_app/sellers/controllers/seller_controller.dart';
import 'package:samhori_account_app/sellers/controllers/seller_cost_controller.dart';
import 'package:samhori_account_app/sellers/controllers/seller_customer_controller.dart';
import 'package:samhori_account_app/sellers/controllers/seller_payment_controller.dart';
import 'package:samhori_account_app/sellers/views/seller_list_view.dart';
import 'package:samhori_account_app/general_costs/controllers/general_costs_controller.dart';
import 'package:samhori_account_app/general_costs/views/general_costs_list_view.dart';
import 'package:samhori_account_app/monthly_stats/bindings/monthly_stats_binding.dart';
import 'package:samhori_account_app/monthly_stats/controllers/monthly_stats_controller.dart';
import 'package:samhori_account_app/monthly_stats/views/monthly_stats_view.dart';
import 'home/views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz_data.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
  await DatabaseService.database;
  Get.put(AttachmentController());
  Get.put(CustomerController());
  Get.put(PaymentController());
  Get.put(ServiceController());
  Get.put(ServiceCostController());
  Get.put(MaterialController());
  Get.put(SellerController());
  Get.put(SellerPaymentController());
  Get.put(SellerCostController());
  Get.put(SellerCustomerController());
  Get.put(TelegramService());
  Get.put(GeneralCostsController());
  Get.put(MonthlyStatsController());
  Get.put(BackupController());
  runApp(const SamhoriApp());
}

class SamhoriApp extends StatefulWidget {
  const SamhoriApp({super.key});

  @override
  State<SamhoriApp> createState() => _SamhoriAppState();
}

class _SamhoriAppState extends State<SamhoriApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    await NotificationService.initialize();
    await NotificationService.scheduleDailyBackupReminder();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Get.find<TelegramService>().flushPendingMessages();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'حسابات السمهوري',
      navigatorKey: NotificationService.navigatorKey,
      locale: const Locale('ar'),
      fallbackLocale: const Locale('ar'),
      textDirection: TextDirection.rtl,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const HomeView()),
        GetPage(
          name: '/customers',
          page: () => const CustomerListView(),
          binding: CustomerBinding(),
        ),
        GetPage(
          name: '/materials',
          page: () => const MaterialListView(),
          binding: MaterialBinding(),
        ),
        GetPage(
          name: '/sellers',
          page: () => const SellerListView(),
          binding: SellerBinding(),
        ),
        GetPage(
          name: '/general-costs',
          page: () => const GeneralCostsListView(),
        ),
        GetPage(
          name: '/monthly-stats',
          page: () => const MonthlyStatsView(),
          binding: MonthlyStatsBinding(),
        ),
      ],
    );
  }
}
