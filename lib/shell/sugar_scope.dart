import 'package:flutter/widgets.dart';

import 'package:sugarloop/progression/player_progress.dart';
import 'package:sugarloop/services/sugar_services.dart';

/// Provides the save, audio, and seams to every route.
class SugarScope extends InheritedNotifier<PlayerProgress> {
  SugarScope({required this.services, required super.child, super.key})
    : super(notifier: services.progress);

  final SugarServices services;

  static SugarServices of(BuildContext context) {
    final SugarScope? scope = context
        .dependOnInheritedWidgetOfExactType<SugarScope>();
    assert(scope != null, 'SugarScope is missing above this widget');
    return scope!.services;
  }

  static SugarServices? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<SugarScope>()?.services;
  }

  /// Subscribes when the scope is present, and returns null when it is not.
  static SugarServices? watch(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SugarScope>()?.services;
  }
}
