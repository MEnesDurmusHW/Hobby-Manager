import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/hobby.dart';
import '../models/event.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    // Initialize timezone data
    tz.initializeTimeZones();

    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    try {
      final result = await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      _isInitialized = result ?? false;
      
      if (_isInitialized) {
        await _requestPermissions();
      }
      
      return _isInitialized;
    } catch (e) {
      debugPrint('Notification initialization error: $e');
      return false;
    }
  }

  Future<void> _requestPermissions() async {
    // iOS için izinleri iste
    await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
    
    // Android için izinleri iste (Android 13+)
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Burada notification'a tıklandığında yapılacak işlemler
    // Örneğin: specific bir ekrana yönlendirme
  }

  // Hobi hatırlatıcısı göster
  Future<void> showHobbyReminder(Hobby hobby) async {
    if (!_isInitialized) {
      await initialize();
    }

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'hobby_reminders',
        'Hobi Hatırlatıcıları',
        channelDescription: 'Hobiler için hatırlatma bildirimleri',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.show(
      hobby.id ?? 0,
      'Hobi Zamanı! 🎯',
      '${hobby.name} için ${hobby.duration} dakika ayırma zamanı geldi!',
      notificationDetails,
      payload: 'hobby_${hobby.id}',
    );
  }

  // Etkinlik hatırlatıcısı göster
  Future<void> showEventReminder(Event event) async {
    if (!_isInitialized) {
      await initialize();
    }

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'event_reminders',
        'Etkinlik Hatırlatıcıları',
        channelDescription: 'Etkinlikler için hatırlatma bildirimleri',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.show(
      event.id ?? 0 + 10000, // Event ID'lerini hobby ID'lerinden ayırt etmek için
      'Etkinlik Zamanı! 📅',
      '${event.name} ${event.location != null ? '(${event.location})' : ''} etkinliğiniz yaklaşıyor!',
      notificationDetails,
      payload: 'event_${event.id}',
    );
  }

  // Zamanlanmış hobi hatırlatıcısı
  Future<void> scheduleHobbyReminder(Hobby hobby, DateTime scheduledTime) async {
    if (!_isInitialized) {
      await initialize();
    }

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduled_hobby_reminders',
        'Zamanlanmış Hobi Hatırlatıcıları',
        channelDescription: 'Belirlenen saatlerde hobi hatırlatmaları',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.zonedSchedule(
      hobby.id ?? 0 + 20000, // Scheduled notification'lar için farklı ID range
      'Hobi Hatırlatıcısı 🎯',
      '${hobby.name} hobisi için planladığınız zaman geldi! (${hobby.duration} dk)',
      tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails,
      payload: 'scheduled_hobby_${hobby.id}',
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Etkinlik için zamanlanmış hatırlatıcı (etkinlikten 15 dk önce)
  Future<void> scheduleEventReminder(Event event) async {
    if (!_isInitialized) {
      await initialize();
    }

    final reminderTime = event.dateTime.subtract(const Duration(minutes: 15));
    
    // Geçmiş tarih kontrolü
    if (reminderTime.isBefore(DateTime.now())) {
      return;
    }

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduled_event_reminders',
        'Zamanlanmış Etkinlik Hatırlatıcıları',
        channelDescription: 'Etkinlik başlamadan önce hatırlatmalar',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.zonedSchedule(
      event.id ?? 0 + 30000, // Event reminder'lar için farklı ID range
      'Etkinlik Yaklaşıyor! 📅',
      '${event.name} etkinliğiniz 15 dakika sonra başlayacak${event.location != null ? ' (${event.location})' : ''}',
      tz.TZDateTime.from(reminderTime, tz.local),
      notificationDetails,
      payload: 'event_reminder_${event.id}',
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Haftalık özet bildirimi (Pazartesi sabahı)
  Future<void> scheduleWeeklyReport() async {
    if (!_isInitialized) {
      await initialize();
    }

    final now = DateTime.now();
    var nextMonday = DateTime(now.year, now.month, now.day);
    
    // Bir sonraki Pazartesi'yi bul
    while (nextMonday.weekday != DateTime.monday) {
      nextMonday = nextMonday.add(const Duration(days: 1));
    }
    
    // Pazartesi sabah 9'da ayarla
    nextMonday = DateTime(nextMonday.year, nextMonday.month, nextMonday.day, 9, 0);

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'weekly_reports',
        'Haftalık Raporlar',
        channelDescription: 'Haftalık hobi ilerleme raporları',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.zonedSchedule(
      999999, // Unique ID for weekly report
      'Haftalık Rapor Hazır! 📊',
      'Geçen haftaki hobi ilerlemelerinizi kontrol edin ve yeni hafta için planlar yapın!',
      tz.TZDateTime.from(nextMonday, tz.local),
      notificationDetails,
      payload: 'weekly_report',
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  // Tüm bildirimleri iptal et
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Belirli bir notification'ı iptal et
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Hobi ile ilgili tüm bildirimleri iptal et
  Future<void> cancelHobbyNotifications(int hobbyId) async {
    await _notifications.cancel(hobbyId); // Regular reminder
    await _notifications.cancel(hobbyId + 20000); // Scheduled reminder
  }

  // Etkinlik ile ilgili tüm bildirimleri iptal et
  Future<void> cancelEventNotifications(int eventId) async {
    await _notifications.cancel(eventId + 10000); // Immediate reminder
    await _notifications.cancel(eventId + 30000); // Scheduled reminder
  }

  // Notification izinlerini kontrol et
  Future<bool> areNotificationsEnabled() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    return await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.checkPermissions()
        .then((permissions) => permissions?.isEnabled ?? false) ?? false;
  }
}
