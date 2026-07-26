import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:get/get.dart';

import 'package:samhori_account_app/backup/controllers/backup_controller.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Future<void> initialize() async {
    debugPrint('[NotificationService] initialize: starting');
    tz_data.initializeTimeZones();
    debugPrint('[NotificationService] initialize: timezones initialized');

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
    debugPrint('[NotificationService] initialize: done');
  }

  static void _onNotificationTap(NotificationResponse response) {
    debugPrint('[NotificationService] _onNotificationTap: response=$response');
    debugPrint('[NotificationService] _onNotificationTap: payload=${response.payload}');
    debugPrint('[NotificationService] _onNotificationTap: actionId=${response.actionId}');

    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const _RedirectHome()),
      (route) => false,
    );
    debugPrint('[NotificationService] _onNotificationTap: navigated to _RedirectHome');
    Future.delayed(const Duration(milliseconds: 500), () {
      debugPrint('[NotificationService] _onNotificationTap: checking BackupController registration');
      if (Get.isRegistered<BackupController>()) {
        debugPrint('[NotificationService] _onNotificationTap: BackupController found, calling backupNow');
        Get.find<BackupController>().backupNow();
      } else {
        debugPrint('[NotificationService] _onNotificationTap: BackupController NOT registered');
      }
    });
  }

  static Future<void> scheduleDailyBackupReminder() async {
    debugPrint('[NotificationService] scheduleDailyBackupReminder: starting');
    await _plugin.cancelAll();
    debugPrint('[NotificationService] scheduleDailyBackupReminder: cancelled all existing');

    final now = DateTime.now();
    final scheduled = tz.TZDateTime.local(now.year, now.month, now.day, 21, 0);
    debugPrint('[NotificationService] scheduleDailyBackupReminder: now=$now');
    debugPrint('[NotificationService] scheduleDailyBackupReminder: scheduled=$scheduled');
    debugPrint('[NotificationService] scheduleDailyBackupReminder: isBefore=${scheduled.isBefore(now)}');

    const androidDetails = AndroidNotificationDetails(
      'backup_reminder_channel',
      'تذكير النسخ الاحتياطي',
      channelDescription: 'تذكير يومي لعمل نسخة احتياطية من قاعدة البيانات',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      0,
      'النسخ الاحتياطي',
      'حان وقت عمل نسخة احتياطية لقاعدة البيانات',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    debugPrint('[NotificationService] scheduleDailyBackupReminder: done');
  }
}

class _RedirectHome extends StatelessWidget {
  const _RedirectHome();

  @override
  Widget build(BuildContext context) {
    debugPrint('[_RedirectHome] build');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('[_RedirectHome] addPostFrameCallback: calling Get.offAllNamed(/)');
      Get.offAllNamed('/');
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
