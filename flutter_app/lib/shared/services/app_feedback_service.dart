import 'dart:io';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Actions exposed from the student profile. The Play listing belongs to the
/// student Android flavor, so these promotion actions are Android-only.
class AppFeedbackService {
  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.socialstudyapp.social_study_app';
  static const _shareChannel = MethodChannel('com.socialstudyapp.app/share');

  static bool get hasPlayListing => Platform.isAndroid;

  static Future<bool> rateApp() async {
    if (!hasPlayListing) return false;
    final marketUri =
        Uri.parse('market://details?id=com.socialstudyapp.social_study_app');
    try {
      if (await launchUrl(marketUri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {
      // A device without the Play Store can still open the web listing.
    }
    return launchUrl(Uri.parse(playStoreUrl),
        mode: LaunchMode.externalApplication);
  }

  static Future<void> shareApp() async {
    await _shareChannel.invokeMethod<void>('shareText', {
      'text':
          'Study with AI practice questions, flashcards, and progress tracking on Social Studying AI. $playStoreUrl',
    });
  }

  static Future<bool> sendFeedback() => launchUrl(
        Uri(
          scheme: 'mailto',
          path: 'support@socialstudying.ai',
          queryParameters: {'subject': 'Social Studying AI feedback'},
        ),
        mode: LaunchMode.externalApplication,
      );
}
