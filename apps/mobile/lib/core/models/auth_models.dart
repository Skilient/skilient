import 'package:flutter/foundation.dart';

import 'json_helpers.dart';

enum AccountRole {
  unspecified('unspecified'),
  student('student'),
  faculty('faculty'),
  recruiter('recruiter'),
  universityAdmin('university_admin');

  const AccountRole(this.wireValue);
  final String wireValue;

  static AccountRole fromJson(Object? raw) {
    if (raw == null) return AccountRole.unspecified;
    if (raw is int) {
      switch (raw) {
        case 1:
          return AccountRole.student;
        case 2:
          return AccountRole.faculty;
        case 3:
          return AccountRole.recruiter;
        case 4:
          return AccountRole.universityAdmin;
        default:
          return AccountRole.unspecified;
      }
    }
    final s = raw.toString().trim().toUpperCase();
    switch (s) {
      case 'ACCOUNT_ROLE_STUDENT':
      case 'STUDENT':
        return AccountRole.student;
      case 'ACCOUNT_ROLE_FACULTY':
      case 'FACULTY':
        return AccountRole.faculty;
      case 'ACCOUNT_ROLE_RECRUITER':
      case 'RECRUITER':
        return AccountRole.recruiter;
      case 'ACCOUNT_ROLE_UNIVERSITY_ADMIN':
      case 'UNIVERSITY_ADMIN':
        return AccountRole.universityAdmin;
      default:
        return AccountRole.unspecified;
    }
  }
}

@immutable
class Portals {
  const Portals({
    this.recruiter = false,
    this.university = false,
  });

  final bool recruiter;
  final bool university;

  factory Portals.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const Portals();
    return Portals(
      recruiter: readBool(json, 'recruiter'),
      university: readBool(json, 'university'),
    );
  }

  Map<String, dynamic> toJson() => {
        'recruiter': recruiter,
        'university': university,
      };
}

@immutable
class SessionTokens {
  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.sessionId,
    required this.aal,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String sessionId;
  final String aal;

  bool get isAal2 => aal == 'aal2';

  bool isExpiringWithin(Duration window, {DateTime? now}) {
    final current = now ?? DateTime.now().toUtc();
    return expiresAt.difference(current) <= window;
  }

  factory SessionTokens.fromRpcSession(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final current = (now ?? DateTime.now()).toUtc();
    final ttl = readInt(
      json,
      'expiresInSeconds',
      snake: 'expires_in_seconds',
      fallback: 600,
    );
    final explicitExpiry = readDateTime(json, 'expiresAt', snake: 'expires_at');
    return SessionTokens(
      accessToken: readString(json, 'accessToken', snake: 'access_token'),
      refreshToken: readString(json, 'refreshToken', snake: 'refresh_token'),
      expiresAt: explicitExpiry ?? current.add(Duration(seconds: ttl)),
      sessionId: readString(json, 'sessionId', snake: 'session_id'),
      aal: readString(json, 'aal', fallback: 'aal1'),
    );
  }

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
        'sessionId': sessionId,
        'aal': aal,
      };
}

@immutable
class GateState {
  const GateState({
    required this.hasProfile,
    required this.role,
    required this.universityId,
    required this.onboardingComplete,
    required this.onboardingStep,
    required this.agreementVersion,
    required this.agreementAccepted,
    required this.emailAllowed,
    required this.status,
    required this.portals,
    this.hasAcceptedBefore = false,
  });

  final bool hasProfile;
  final AccountRole role;
  final String universityId;
  final bool onboardingComplete;
  final int onboardingStep;
  final int agreementVersion;
  final bool agreementAccepted;
  final bool emailAllowed;

  /// `active` | `graduate` | `deleting`
  final String status;
  final Portals portals;
  final bool hasAcceptedBefore;

  factory GateState.fromJson(Map<String, dynamic> json) {
    return GateState(
      hasProfile: readBool(json, 'hasProfile', snake: 'has_profile'),
      role: AccountRole.fromJson(readField(json, 'role')),
      universityId: readString(json, 'universityId', snake: 'university_id'),
      onboardingComplete: readBool(
        json,
        'onboardingComplete',
        snake: 'onboarding_complete',
      ),
      onboardingStep: readInt(
        json,
        'onboardingStep',
        snake: 'onboarding_step',
        fallback: 1,
      ),
      agreementVersion: readInt(
        json,
        'agreementVersion',
        snake: 'agreement_version',
      ),
      agreementAccepted: readBool(
        json,
        'agreementAccepted',
        snake: 'agreement_accepted',
      ),
      emailAllowed: readBool(json, 'emailAllowed', snake: 'email_allowed'),
      status: readString(json, 'status', fallback: 'active'),
      portals: Portals.fromJson(readMap(json, 'portals')),
      hasAcceptedBefore: readBool(
        json,
        'hasAcceptedBefore',
        snake: 'has_accepted_before',
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'hasProfile': hasProfile,
        'role': role.wireValue,
        'universityId': universityId,
        'onboardingComplete': onboardingComplete,
        'onboardingStep': onboardingStep,
        'agreementVersion': agreementVersion,
        'agreementAccepted': agreementAccepted,
        'emailAllowed': emailAllowed,
        'status': status,
        'portals': portals.toJson(),
        'hasAcceptedBefore': hasAcceptedBefore,
      };
}

@immutable
class AuthAccount {
  const AuthAccount({
    required this.userId,
    required this.email,
    required this.hasPassword,
  });

  final String userId;
  final String email;
  final bool hasPassword;

  factory AuthAccount.fromJson(Map<String, dynamic> json) => AuthAccount(
        userId: readString(json, 'userId', snake: 'user_id'),
        email: readString(json, 'email'),
        hasPassword: readBool(json, 'hasPassword', snake: 'has_password'),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'email': email,
        'hasPassword': hasPassword,
      };
}

@immutable
class AgreementVersion {
  const AgreementVersion({
    required this.version,
    this.title = '',
    this.summaryMd = '',
    this.bodyMd = '',
  });

  final int version;
  final String title;
  final String summaryMd;
  final String bodyMd;

  factory AgreementVersion.fromJson(Map<String, dynamic> json) =>
      AgreementVersion(
        version: readInt(json, 'version'),
        title: readString(json, 'title'),
        summaryMd: readString(json, 'summaryMd', snake: 'summary_md'),
        bodyMd: readString(json, 'bodyMd', snake: 'body_md'),
      );

  Map<String, dynamic> toJson() => {
        'version': version,
        'title': title,
        'summaryMd': summaryMd,
        'bodyMd': bodyMd,
      };
}

@immutable
class SigninStatus {
  const SigninStatus({
    required this.failures,
    required this.captchaRequired,
    required this.retryAfterSeconds,
  });

  final int failures;
  final bool captchaRequired;
  final int retryAfterSeconds;

  factory SigninStatus.fromJson(Map<String, dynamic> json) => SigninStatus(
        failures: readInt(json, 'failures'),
        captchaRequired: readBool(
          json,
          'captchaRequired',
          snake: 'captcha_required',
        ),
        retryAfterSeconds: readInt(
          json,
          'retryAfterSeconds',
          snake: 'retry_after_seconds',
        ),
      );
}

@immutable
class SecurityEvent {
  const SecurityEvent({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.userAgent = '',
    this.detail = '',
  });

  final String id;
  final String kind;
  final String createdAt;
  final String userAgent;
  final String detail;

  factory SecurityEvent.fromJson(Map<String, dynamic> json) => SecurityEvent(
        id: readString(json, 'id'),
        kind: readString(json, 'kind', snake: 'event_type'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        userAgent: readString(json, 'userAgent', snake: 'user_agent'),
        detail: readString(json, 'detail'),
      );
}

@immutable
class ActiveSession {
  const ActiveSession({
    required this.sessionId,
    required this.createdAt,
    required this.lastSeenAt,
    required this.isCurrent,
    this.userAgent = '',
    this.aal = 'aal1',
  });

  final String sessionId;
  final String createdAt;
  final String lastSeenAt;
  final bool isCurrent;
  final String userAgent;
  final String aal;

  factory ActiveSession.fromJson(Map<String, dynamic> json) => ActiveSession(
        sessionId: readString(json, 'sessionId', snake: 'session_id'),
        createdAt: readString(json, 'createdAt', snake: 'created_at'),
        lastSeenAt: readString(json, 'lastSeenAt', snake: 'last_seen_at'),
        isCurrent: readBool(json, 'isCurrent', snake: 'is_current'),
        userAgent: readString(json, 'userAgent', snake: 'user_agent'),
        aal: readString(json, 'aal', fallback: 'aal1'),
      );
}

@immutable
class UniversityOption {
  const UniversityOption({
    required this.id,
    required this.name,
    required this.slug,
    required this.live,
  });

  final String id;
  final String name;
  final String slug;
  final bool live;

  factory UniversityOption.fromJson(Map<String, dynamic> json) =>
      UniversityOption(
        id: readString(json, 'id'),
        name: readString(json, 'name'),
        slug: readString(json, 'slug'),
        live: readBool(json, 'live'),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'live': live,
      };
}

@immutable
class DomainEntry {
  const DomainEntry({
    required this.domain,
    required this.universities,
  });

  final String domain;
  final List<UniversityOption> universities;

  factory DomainEntry.fromJson(Map<String, dynamic> json) => DomainEntry(
        domain: readString(json, 'domain'),
        universities: readMapList(json, 'universities')
            .map(UniversityOption.fromJson)
            .toList(),
      );
}
