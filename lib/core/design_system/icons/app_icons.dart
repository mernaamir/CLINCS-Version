import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:lucide_icons_flutter/lucide_icons_400.dart';

/// The app's icons, from Lucide (ADR 0007). Features use these names and
/// never import Lucide (architecture test).
///
/// Every icon the canvas draws has a name here. Lucide weights:
/// 300 ≈ stroke 1.55 for content (plan §3: 1.5), 400 = stroke 2 for the tab
/// bar and header controls (canvas: 1.8–2).
///
/// `Dir` icons point a direction and mirror in RTL: "back" points right in
/// Arabic.
abstract final class AppIcons {
  // Tab bar and header (weight 400).
  static const IconData tabToday = LucideIcons400.clock;
  static const IconData tabSchedule = LucideIcons400.calendar;
  static const IconData tabEmergency = LucideIcons400.siren;
  static const IconData tabMore = LucideIcons400.ellipsis;
  static const IconData notifications = LucideIcons400.bell;
  static const IconData back = LucideIcons400.chevronLeftDir;
  static const IconData close = LucideIcons400.x;

  // Content (weight 300).
  static const IconData forward = LucideIcons300.chevronRightDir;
  static const IconData expand = LucideIcons300.chevronDown;
  static const IconData time = LucideIcons300.clock;
  static const IconData date = LucideIcons300.calendar;
  static const IconData dateCancelled = LucideIcons300.calendarX;
  static const IconData add = LucideIcons300.plus;
  static const IconData done = LucideIcons300.check;
  static const IconData search = LucideIcons300.search;
  static const IconData delete = LucideIcons300.trash2;
  static const IconData alert = LucideIcons300.circleAlert;
  static const IconData locked = LucideIcons300.lock;
  static const IconData file = LucideIcons300.file;
  static const IconData showPassword = LucideIcons300.eye;
  static const IconData hidePassword = LucideIcons300.eyeOff;
  static const IconData signOut = LucideIcons300.logOutDir;
  static const IconData emergency = LucideIcons300.siren;
  static const IconData emergencyOff = LucideIcons300.sirenOff;
  static const IconData notificationsOff = LucideIcons300.bellOff;
  static const IconData notificationsOn = LucideIcons300.bell;
  static const IconData accountRemoved = LucideIcons300.userX;
  static const IconData insurance = LucideIcons300.shield;
  static const IconData offline = LucideIcons300.wifiOff;
  static const IconData photo = LucideIcons300.camera;
  static const IconData moveUp = LucideIcons300.arrowUp;
  static const IconData moveDown = LucideIcons300.arrowDown;
  static const IconData branch = LucideIcons300.house;
  static const IconData ad = LucideIcons300.megaphone;
  static const IconData patients = LucideIcons300.users;
  static const IconData doctors = LucideIcons300.stethoscope;
  static const IconData settings = LucideIcons300.settings;
  static const IconData clinic = LucideIcons300.building2;
  static const IconData attendance = LucideIcons300.calendarCheck;
}
