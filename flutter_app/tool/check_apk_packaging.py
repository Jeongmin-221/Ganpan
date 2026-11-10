"""Check that the classes an APK's manifest starts actually exist in its dex.

Device QA on 2026-11-11 found a debug APK whose merged manifest declared
androidx.work.WorkManagerInitializer (from ai-delivery -> asset-delivery ->
work-runtime) while its dex did not contain the class, because stale
incremental dex output was reused. The app crashed before Flutter started.
The asset audit (tool/check_apk_assets.py) cannot see this, so run both:

    python tool/check_apk_packaging.py build/app/outputs/flutter-apk/app-debug.apk

Exit code 0 means every component the system instantiates on its own
(application, activities, services, receivers, providers, androidx.startup
initializers) plus the Play AI pack classes the app calls are in the dex.
"""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import zipfile

COMPONENTS = {'application', 'activity', 'activity-alias', 'service', 'receiver', 'provider'}

# Called from Kotlin (HyAiPackBridge.kt) and needed at startup via
# androidx.startup; checked even if a future manifest stops listing them.
ALWAYS_REQUIRED = [
    'androidx.startup.InitializationProvider',
    'androidx.work.WorkManagerInitializer',
    'com.google.android.play.core.aipacks.AiPackManagerFactory',
    'com.ganpan.ganpan.MainActivity',
]


def find_aapt2():
    sdk = os.environ.get('ANDROID_HOME') or os.environ.get('ANDROID_SDK_ROOT') or str(
        Path.home() / 'AppData/Local/Android/Sdk')
    tools = sorted((Path(sdk) / 'build-tools').glob('*/aapt2*'))
    if not tools:
        raise SystemExit('aapt2 not found; set ANDROID_HOME')
    return str(tools[-1])


def manifest_classes(xmltree):
    """Class names the platform loads by reflection, from `aapt2 dump xmltree`."""
    names, element, startup_meta = set(), None, None
    package = ''
    for line in xmltree.splitlines():
        if m := re.match(r'\s*E: ([\w-]+)', line):
            element, startup_meta = m.group(1), None
            continue
        attr = re.match(r'\s*A: http://schemas.android.com/apk/res/android:(name|value)\([^)]*\)="([^"]*)"', line)
        if m := re.match(r'\s*A: package="([^"]*)"', line):
            package = m.group(1)
        if not attr:
            continue
        key, value = attr.groups()
        if element in COMPONENTS and key == 'name':
            names.add(package + value if value.startswith('.') else value)
        elif element == 'meta-data' and key == 'name':
            startup_meta = value
        elif element == 'meta-data' and key == 'value' and value == 'androidx.startup' and startup_meta:
            names.add(startup_meta)
    return names


def dex_descriptors(apk):
    with zipfile.ZipFile(apk) as z:
        return b''.join(z.read(n) for n in z.namelist() if re.fullmatch(r'classes\d*\.dex', n))


def missing_classes(classes, dex):
    return sorted(c for c in classes if ('L' + c.replace('.', '/') + ';').encode() not in dex)


def check(apk, aapt2=None):
    xml = subprocess.run([aapt2 or find_aapt2(), 'dump', 'xmltree', '--file', 'AndroidManifest.xml', str(apk)],
                         capture_output=True, text=True, encoding='utf-8', check=True).stdout
    # android.* framework classes live on the device, not in the APK.
    required = {c for c in manifest_classes(xml) | set(ALWAYS_REQUIRED) if not c.startswith('android.')}
    missing = missing_classes(required, dex_descriptors(apk))
    return {'apk': str(apk), 'checked': len(required), 'missing': missing, 'ok': not missing}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('apk')
    result = check(parser.parse_args().apk)
    print(json.dumps(result, ensure_ascii=False))
    sys.exit(0 if result['ok'] else 1)


if __name__ == '__main__':
    main()
