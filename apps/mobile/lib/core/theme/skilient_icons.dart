import 'package:flutter/material.dart';

/// Consistent single-weight rounded icon set for Skilient Mobile.
/// Centralized here so all feature modules share uniform iconography
/// (and stay compatible with Flutter 3.47's `final class IconData`).
abstract final class SkilientIcons {
  // Navigation dock
  static const IconData home = Icons.home_outlined;
  static const IconData homeFill = Icons.home_rounded;
  static const IconData openings = Icons.explore_outlined;
  static const IconData openingsFill = Icons.explore_rounded;
  static const IconData ventures = Icons.rocket_launch_outlined;
  static const IconData venturesFill = Icons.rocket_launch_rounded;
  static const IconData chat = Icons.chat_bubble_outline_rounded;
  static const IconData chatFill = Icons.chat_bubble_rounded;
  static const IconData profile = Icons.person_outline_rounded;
  static const IconData profileFill = Icons.person_rounded;

  // Proof & verification
  static const IconData verified = Icons.verified_rounded;
  static const IconData shield = Icons.verified_user_outlined;
  static const IconData badge = Icons.badge_outlined;
  static const IconData certificate = Icons.workspace_premium_outlined;
  static const IconData qrCode = Icons.qr_code_2_rounded;
  static const IconData qrScanner = Icons.qr_code_scanner_rounded;

  // Feed & actions
  static const IconData comment = Icons.mode_comment_outlined;
  static const IconData share = Icons.send_outlined;
  static const IconData globe = Icons.public_rounded;
  static const IconData more = Icons.more_horiz_rounded;
  static const IconData check = Icons.check_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData warning = Icons.error_outline_rounded;
  static const IconData article = Icons.article_outlined;
  static const IconData idea = Icons.lightbulb_outline_rounded;
  static const IconData calendar = Icons.calendar_today_outlined;
  static const IconData ticket = Icons.confirmation_number_outlined;
  static const IconData clock = Icons.schedule_rounded;
  static const IconData offline = Icons.cloud_off_rounded;
  static const IconData imageBroken = Icons.broken_image_outlined;
  static const IconData add = Icons.add_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData bell = Icons.notifications_outlined;
  static const IconData settings = Icons.settings_outlined;
  static const IconData lock = Icons.lock_outline_rounded;
  static const IconData pin = Icons.push_pin_outlined;
  static const IconData archive = Icons.archive_outlined;
  static const IconData upload = Icons.upload_file_outlined;
  static const IconData download = Icons.download_rounded;
  static const IconData link = Icons.link_rounded;
  static const IconData people = Icons.group_outlined;
  static const IconData arrowUp = Icons.arrow_upward_rounded;
  static const IconData arrowDown = Icons.arrow_downward_rounded;
}
