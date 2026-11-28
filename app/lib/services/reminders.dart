import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../strings.dart';

/// Aviso diario opcional («¡Hay reto nuevo!») a la hora que elija el jugador.
/// Solo en móvil; en la web no hace nada.
class Reminders {
  Reminders._();
  static final Reminders instance = Reminders._();

  static const _kEnabled = 'reminder_enabled';
  static const _kMinutes = 'reminder_minutes';
  static const defaultMinutes = 20 * 60 + 30;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> isEnabled() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kEnabled) ?? false;
  }

  Future<TimeOfDay> time() async {
    final p = await SharedPreferences.getInstance();
    final m = p.getInt(_kMinutes) ?? defaultMinutes;
    return TimeOfDay(hour: m ~/ 60, minute: m % 60);
  }

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Madrid'));
    }
    await _plugin.initialize(
      const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    _ready = true;
  }

  /// Activa el aviso a esa hora. Devuelve false si el jugador no da permiso.
  Future<bool> enable(TimeOfDay at) async {
    if (!supported) return false;
    try {
      await _init();
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return false;
      await _schedule(at);
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kEnabled, true);
      await p.setInt(_kMinutes, at.hour * 60 + at.minute);
      return true;
    } catch (e) {
      debugPrint('[didacquiz] avisos no disponibles: $e');
      return false;
    }
  }

  Future<void> disable() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kEnabled, false);
    if (!supported) return;
    try {
      await _init();
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('[didacquiz] no se pudo cancelar el aviso: $e');
    }
  }

  /// Vuelve a programar al abrir la app (cambia el idioma o la zona horaria).
  Future<void> refresh() async {
    if (!supported || !await isEnabled()) return;
    try {
      await _init();
      await _schedule(await time());
    } catch (e) {
      debugPrint('[didacquiz] no se pudo reprogramar el aviso: $e');
    }
  }

  Future<void> _schedule(TimeOfDay at) async {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, at.hour, at.minute);
    if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
    await _plugin.cancelAll();
    await _plugin.zonedSchedule(
      1,
      tr('reminder_title'),
      tr('reminder_body'),
      when,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_challenge',
          'Reto diario',
          channelDescription: 'Aviso diario del reto de cine',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
