import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_study_app/shared/services/app_feedback_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.socialstudyapp.app/share');

  test(
      'shareApp sends the student Play listing through the native share channel',
      () async {
    String? sharedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'shareText');
      sharedText = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    await AppFeedbackService.shareApp();

    expect(sharedText, contains(AppFeedbackService.playStoreUrl));
    expect(sharedText, contains('practice questions'));
  });
}
