import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppearanceChoice { light, dark, auto }

/// Claro, oscuro, o según la hora local del teléfono.
class AppearanceController extends ChangeNotifier with WidgetsBindingObserver {
  AppearanceController._();

  static final instance = AppearanceController._();
  static const dayStartHour = 7;
  static const nightStartHour = 19;
  static const _preferenceKey = 'appearance_choice';

  AppearanceChoice choice = AppearanceChoice.auto;
  Timer? _clock;
  bool _dark = false;

  bool get isDark => _dark;

  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_preferenceKey);
    choice = AppearanceChoice.values.asNameMap()[stored] ?? AppearanceChoice.auto;
    _dark = _resolveDark();
    _armClock();
  }

  Future<void> setChoice(AppearanceChoice value) async {
    if (choice == value) return;
    choice = value;
    _armClock();
    if (_syncDark()) {
      _scheduleRebuild();
    } else {
      notifyListeners();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferenceKey, value.name);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _publish();
  }

  bool _resolveDark() {
    if (choice == AppearanceChoice.dark) return true;
    if (choice == AppearanceChoice.light) return false;
    final hour = DateTime.now().hour;
    return hour >= nightStartHour || hour < dayStartHour;
  }

  /// True when claro/oscuro actually changes. Choosing Horario de día, estando
  /// en claro, no cambia el fondo, pero la selección sí tiene que actualizarse.
  bool _syncDark() {
    final next = _resolveDark();
    if (next == _dark) return false;
    _dark = next;
    return true;
  }

  void _publish() {
    if (!_syncDark()) return;
    _scheduleRebuild();
  }

  void _scheduleRebuild() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    final midFrame = phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks;
    if (midFrame) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _rebuild());
      return;
    }
    _rebuild();
  }

  void _rebuild() {
    notifyListeners();
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return;
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }
    visit(root);
  }

  void _armClock() {
    _clock?.cancel();
    _clock = null;
    if (choice != AppearanceChoice.auto) return;
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => _publish());
  }
}
