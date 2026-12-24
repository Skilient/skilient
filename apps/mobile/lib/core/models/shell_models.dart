import 'package:flutter/foundation.dart';

import 'json_helpers.dart';

@immutable
class ShellMe {
  const ShellMe({
    required this.userId,
    required this.fullName,
    required this.username,
    required this.avatarPath,
    required this.universityId,
    required this.universityName,
    required this.role,
    required this.status,
    required this.onboardingComplete,
  });

  final String userId;
  final String fullName;
  final String username;
  final String avatarPath;
  final String universityId;
  final String universityName;
  final String role;
  final String status;
  final bool onboardingComplete;

  factory ShellMe.fromJson(Map<String, dynamic> json) => ShellMe(
        userId: readString(json, 'userId', snake: 'user_id'),
        fullName: readString(json, 'fullName', snake: 'full_name'),
        username: readString(json, 'username'),
        avatarPath: readString(json, 'avatarPath', snake: 'avatar_path'),
        universityId: readString(json, 'universityId', snake: 'university_id'),
        universityName: readString(
          json,
          'universityName',
          snake: 'university_name',
        ),
        role: readString(json, 'role'),
        status: readString(json, 'status'),
        onboardingComplete: readBool(
          json,
          'onboardingComplete',
          snake: 'onboarding_complete',
        ),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'fullName': fullName,
        'username': username,
        'avatarPath': avatarPath,
        'universityId': universityId,
        'universityName': universityName,
        'role': role,
        'status': status,
        'onboardingComplete': onboardingComplete,
      };
}

@immutable
class ShellBadges {
  const ShellBadges({
    this.chat = 0,
    this.notifications = 0,
    this.friends = 0,
    this.ventures = 0,
    this.openings = 0,
  });

  final int chat;
  final int notifications;
  final int friends;
  final int ventures;
  final int openings;

  int get meHubTotal => notifications + friends;

  ShellBadges copyWith({
    int? chat,
    int? notifications,
    int? friends,
    int? ventures,
    int? openings,
  }) =>
      ShellBadges(
        chat: chat ?? this.chat,
        notifications: notifications ?? this.notifications,
        friends: friends ?? this.friends,
        ventures: ventures ?? this.ventures,
        openings: openings ?? this.openings,
      );

  factory ShellBadges.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ShellBadges();
    return ShellBadges(
      chat: readInt(json, 'chat'),
      notifications: readInt(json, 'notifications'),
      friends: readInt(json, 'friends'),
      ventures: readInt(json, 'ventures'),
      openings: readInt(json, 'openings'),
    );
  }

  Map<String, dynamic> toJson() => {
        'chat': chat,
        'notifications': notifications,
        'friends': friends,
        'ventures': ventures,
        'openings': openings,
      };
}

@immutable
class TourProgress {
  const TourProgress({
    this.started = false,
    this.step = 0,
    this.completed = false,
    this.skipped = false,
  });

  final bool started;
  final int step;
  final bool completed;
  final bool skipped;

  factory TourProgress.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const TourProgress();
    return TourProgress(
      started: readBool(json, 'started'),
      step: readInt(json, 'step'),
      completed: readBool(json, 'completed'),
      skipped: readBool(json, 'skipped'),
    );
  }
}

@immutable
class ShellData {
  const ShellData({
    required this.me,
    required this.badges,
    required this.tour,
  });

  final ShellMe me;
  final ShellBadges badges;
  final TourProgress tour;

  factory ShellData.fromJson(Map<String, dynamic> json) => ShellData(
        me: ShellMe.fromJson(readMap(json, 'me') ?? const {}),
        badges: ShellBadges.fromJson(readMap(json, 'badges')),
        tour: TourProgress.fromJson(readMap(json, 'tour')),
      );
}

@immutable
class TodoCounts {
  const TodoCounts({
    this.total = 0,
    this.requests = 0,
    this.applications = 0,
    this.invites = 0,
    this.confirm = 0,
    this.endorse = 0,
  });

  final int total;
  final int requests;
  final int applications;
  final int invites;
  final int confirm;
  final int endorse;

  factory TodoCounts.fromJson(Map<String, dynamic> json) => TodoCounts(
        total: readInt(json, 'total'),
        requests: readInt(json, 'requests'),
        applications: readInt(json, 'applications'),
        invites: readInt(json, 'invites'),
        confirm: readInt(json, 'confirm'),
        endorse: readInt(json, 'endorse'),
      );
}

@immutable
class NextBestAction {
  const NextBestAction({
    required this.key,
    required this.title,
    required this.body,
    required this.href,
  });

  final String key;
  final String title;
  final String body;
  final String href;

  factory NextBestAction.fromJson(Map<String, dynamic> json) => NextBestAction(
        key: readString(json, 'key'),
        title: readString(json, 'title'),
        body: readString(json, 'body'),
        href: readString(json, 'href'),
      );
}
