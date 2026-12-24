// Run once from the project folder: dart run tool/setup_native.dart
import 'dart:io';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  if (manifest.existsSync()) {
    var s = manifest.readAsStringSync();
    const permissions = [
      'INTERNET', 'POST_NOTIFICATIONS', 'VIBRATE', 'RECEIVE_BOOT_COMPLETED',
      'USE_EXACT_ALARM', 'SCHEDULE_EXACT_ALARM', 'USE_FULL_SCREEN_INTENT',
    ];
    for (final p in permissions) {
      if (!s.contains('android.permission.$p"')) {
        s = s.replaceFirst('<application',
            '<uses-permission android:name="android.permission.$p" />\n    <application');
      }
    }
    const base = 'com.dexterous.flutterlocalnotifications';
    if (!s.contains('ScheduledNotificationReceiver')) {
      s = s.replaceFirst('</application>', '''
    <receiver android:exported="false" android:name="$base.ScheduledNotificationReceiver" />
    <receiver android:exported="false" android:name="$base.ScheduledNotificationBootReceiver">
        <intent-filter>
            <action android:name="android.intent.action.BOOT_COMPLETED" />
            <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        </intent-filter>
    </receiver>
    </application>''');
    }
    if (!s.contains('showWhenLocked')) {
      s = s.replaceFirst('<activity',
          '<activity\n            android:showWhenLocked="true"\n            android:turnScreenOn="true"');
    }
    manifest.writeAsStringSync(s);
    stdout.writeln('Android manifest updated.');
  } else {
    stdout.writeln('No Android manifest found. Run: flutter create --platforms=android,ios .');
  }

  final delegate = File('ios/Runner/AppDelegate.swift');
  if (delegate.existsSync()) {
    var s = delegate.readAsStringSync();
    if (!s.contains('UNUserNotificationCenter') && s.contains('return super.application(')) {
      s = s.replaceFirst('return super.application(',
          'UNUserNotificationCenter.current().delegate = self\n    return super.application(');
      if (!s.contains('import UserNotifications')) s = 'import UserNotifications\n$s';
      delegate.writeAsStringSync(s);
      stdout.writeln('iOS AppDelegate updated.');
    }
  }
}
