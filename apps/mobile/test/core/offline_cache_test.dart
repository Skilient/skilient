import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skilient_mobile/core/models/events_models.dart';
import 'package:skilient_mobile/core/models/profile_models.dart';
import 'package:skilient_mobile/core/storage/offline_cache.dart';

void main() {
  group('OfflineCache', () {
    Future<void> runContractTests(OfflineCache cache) async {
      // Tickets
      const ticket = EventTicket(
        registrationId: 'reg-1',
        eventId: 'ev-1',
        eventTitle: 'NUST Hackathon',
        status: 'confirmed',
        qrPayload: 'signed-qr-payload-v1',
        holderName: 'Ayesha Khan',
      );
      await cache.upsertTicket(ticket);
      final tickets = await cache.getTickets();
      expect(tickets.length, 1);
      expect(tickets.first.qrPayload, 'signed-qr-payload-v1');

      // Per-thread chat drafts
      await cache.saveChatDraft('thread-a', 'Meet at SEECS lobby');
      expect(await cache.getChatDraft('thread-a'), 'Meet at SEECS lobby');
      await cache.saveChatDraft('thread-a', '   ');
      expect(await cache.getChatDraft('thread-a'), isNull);

      // Cached CV & Record snapshots
      const cv = VerifiedCvSummary(
        recordId: 'cv-1',
        code: 'SKL-CV-9021',
        issuedAt: '2026-12-20T00:00:00Z',
        visibility: 'link',
      );
      await cache.saveCachedCv(cv);
      expect((await cache.getCachedCv())?.code, 'SKL-CV-9021');

      const recordEntry = RecordEntry(
        id: 'rec-1',
        kind: 'event',
        title: 'Hackathon Winner',
        issuerName: 'ACM NUST',
        status: 'sealed',
        occurredOn: '2026-12-10',
        code: 'SKL-REC-4410',
      );
      await cache.saveCachedRecordEntries(const [recordEntry]);
      expect((await cache.getCachedRecordEntries()).first.code, 'SKL-REC-4410');

      // Stable 64-char lowercase hex deviceHash + pending Google OAuth PKCE state
      final hash1 = await cache.getOrCreateDeviceHash();
      final hash2 = await cache.getOrCreateDeviceHash();
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(hash1), isTrue);
      expect(hash2, hash1);

      await cache.savePendingGoogleAuth({
        'state': 'mob_abc123',
        'codeVerifier': 'verifier-xyz',
        'agreementVersion': 3,
      });
      final pending = await cache.getPendingGoogleAuth();
      expect(pending?['state'], 'mob_abc123');
      expect(pending?['codeVerifier'], 'verifier-xyz');

      // Theme & deviceHash persist across clearUserData(); pending Google auth clears
      await cache.saveThemeMode(ThemeMode.dark);
      await cache.clearUserData();
      expect(await cache.getTickets(), isEmpty);
      expect(await cache.getCachedCv(), isNull);
      expect(await cache.getCachedRecordEntries(), isEmpty);
      expect(await cache.getPendingGoogleAuth(), isNull);
      expect(await cache.getThemeMode(), ThemeMode.dark);
      expect(await cache.getOrCreateDeviceHash(), hash1);
    }

    test('MemoryOfflineCache satisfies full offline cache contract', () async {
      await runContractTests(MemoryOfflineCache());
    });

    test('SharedPreferencesOfflineCache persists and clears cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      await runContractTests(SharedPreferencesOfflineCache());
    });
  });
}
