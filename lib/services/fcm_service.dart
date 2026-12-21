import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'firestore_service.dart';

class FcmService {
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;

  Future<String?> initializeForUser({
    required String uid,
    required FirestoreService firestoreService,
    required void Function(RemoteMessage message) onForegroundMessage,
    required void Function(RemoteMessage message) onMessageOpened,
  }) async {
    await cancelListeners();

    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

     // ignore: deprecated_member_use
   final token = await _messaging.getToken();
   if (token != null && token.isNotEmpty) {
     await _safeSaveToken(uid, token, firestoreService);
   }

   // ignore: deprecated_member_use
   _tokenSub = _messaging.onTokenRefresh.listen((newToken) {
     _safeSaveToken(uid, newToken, firestoreService);
   });

      // Kondisi 1: Foreground
      _foregroundSub = FirebaseMessaging.onMessage.listen(onForegroundMessage);

      // Kondisi 2: Background (user mengetuk notifikasi)
      _openedAppSub =
          FirebaseMessaging.onMessageOpenedApp.listen(onMessageOpened);

      // Kondisi 3: Terminated (aplikasi dibuka dari notifikasi)
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        onMessageOpened(initialMessage);
      }

      return token;
    } catch (e) {
      debugPrint('FCM init dilewati: $e');
      return null;
    }
  }

  Future<void> _safeSaveToken(
    String uid,
    String token,
    FirestoreService firestoreService,
  ) async {
    try {
      await firestoreService.saveFcmToken(uid: uid, token: token);
    } catch (e) {
      debugPrint('Gagal menyimpan FCM token ke Firestore: $e');
    }
  }

  Future<void> cancelListeners() async {
    await _tokenSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedAppSub?.cancel();
    _tokenSub = null;
    _foregroundSub = null;
    _openedAppSub = null;
  }

  void dispose() {
    cancelListeners();
  }
}