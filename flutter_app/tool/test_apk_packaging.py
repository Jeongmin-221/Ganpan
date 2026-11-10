import unittest

from check_apk_packaging import manifest_classes, missing_classes

MANIFEST = '''N: android=http://schemas.android.com/apk/res/android (line=2)
  E: manifest (line=2)
    A: package="com.ganpan.ganpan" (Raw: "com.ganpan.ganpan")
      E: application (line=58)
        A: http://schemas.android.com/apk/res/android:name(0x01010003)="android.app.Application" (Raw: "android.app.Application")
          E: activity (line=68)
            A: http://schemas.android.com/apk/res/android:name(0x01010003)=".MainActivity" (Raw: ".MainActivity")
              E: meta-data (line=84)
                A: http://schemas.android.com/apk/res/android:name(0x01010003)="io.flutter.embedding.android.NormalTheme" (Raw: "io.flutter.embedding.android.NormalTheme")
          E: provider (line=141)
            A: http://schemas.android.com/apk/res/android:name(0x01010003)="androidx.startup.InitializationProvider" (Raw: "androidx.startup.InitializationProvider")
              E: meta-data (line=145)
                A: http://schemas.android.com/apk/res/android:name(0x01010003)="androidx.work.WorkManagerInitializer" (Raw: "androidx.work.WorkManagerInitializer")
                A: http://schemas.android.com/apk/res/android:value(0x01010024)="androidx.startup" (Raw: "androidx.startup")
          E: receiver (line=173)
            A: http://schemas.android.com/apk/res/android:name(0x01010003)="androidx.work.impl.utils.ForceStopRunnable$BroadcastReceiver" (Raw: "x")
'''


class PackagingTest(unittest.TestCase):
    def test_reads_components_and_startup_initializers_only(self):
        self.assertEqual(manifest_classes(MANIFEST), {
            'android.app.Application',
            'com.ganpan.ganpan.MainActivity',
            'androidx.startup.InitializationProvider',
            'androidx.work.WorkManagerInitializer',
            'androidx.work.impl.utils.ForceStopRunnable$BroadcastReceiver',
        })

    def test_the_device_qa_crash_is_detected(self):
        # Merged manifest names the initializer, stale dex lacks the class.
        dex = b'\x00Landroidx/startup/InitializationProvider;\x00Lcom/ganpan/ganpan/MainActivity;\x00'
        self.assertEqual(
            missing_classes({'androidx.startup.InitializationProvider', 'androidx.work.WorkManagerInitializer',
                             'com.ganpan.ganpan.MainActivity'}, dex),
            ['androidx.work.WorkManagerInitializer'])
        self.assertEqual(missing_classes({'androidx.work.WorkManagerInitializer'},
                                         dex + b'Landroidx/work/WorkManagerInitializer;'), [])


if __name__ == '__main__':
    unittest.main()
