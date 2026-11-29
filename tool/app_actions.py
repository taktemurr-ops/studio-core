"""Android App Actions (Google Asistan) ve iOS Siri App Shortcuts için platform yaması.

Merkezin tool/patch_platforms.py dosyası `flutter create` sonrası çağırır:

    import app_actions  # studio-core/tool (pub önbelleğinden ya da kopyadan)
    app_actions.android(".", [("uyg-hesap-makinesi", "Calculator", "Hesap makinesi"), ...])
    app_actions.ios(".", [...])  # Swift dosyasını yazar; Xcode hedefine ekleme ios_add_file ile

Android: res/xml/shortcuts.xml içinde actions.intent.OPEN_APP_FEATURE yeteneği ve her araç için
satır içi envanter (shortcut + capability-binding); bağlantı biçimi
studioapps://open/tool/<id>. Uygulama tarafı: studio-core lib/apps/app_shortcuts.dart toolFromRoute.
iOS: AppShortcutsProvider (iOS 16+); seçilen araç SharedPreferences'ın 'flutter.pending_tool'
anahtarına yazılır, uygulama açılınca okunur.
"""
import os
import re
from xml.sax.saxutils import escape

SCHEME = "studioapps"


def _xml(s):
    return escape(s, {'"': "&quot;"})


def shortcuts_xml(package, tools):
    rows = []
    for tid, en, tr in tools:
        sid = re.sub(r"[^a-z0-9_]", "_", tid)
        rows.append(f"""    <shortcut android:shortcutId="{sid}" android:enabled="false" android:shortcutShortLabel="@string/aa_{sid}">
        <intent android:action="android.intent.action.VIEW" android:targetPackage="{package}"
            android:data="{SCHEME}://open/tool/{tid}" />
        <capability-binding android:key="actions.intent.OPEN_APP_FEATURE">
            <parameter-binding android:key="feature" android:value="@array/aa_{sid}" />
        </capability-binding>
    </shortcut>""")
    return f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Üretildi: studio-core tool/app_actions.py -->
<shortcuts xmlns:android="http://schemas.android.com/apk/res/android">
    <capability android:name="actions.intent.OPEN_APP_FEATURE">
        <intent android:action="android.intent.action.VIEW" android:targetPackage="{package}">
            <url-template android:value="{SCHEME}://open{{?feature}}" />
            <parameter android:name="feature" android:key="feature" />
        </intent>
    </capability>
{chr(10).join(rows)}
</shortcuts>
"""


def values_xml(tools, lang_index):
    out = ['<?xml version="1.0" encoding="utf-8"?>', "<resources>"]
    for tid, en, tr in tools:
        sid = re.sub(r"[^a-z0-9_]", "_", tid)
        label = tr if lang_index == 0 else en
        out.append(f'    <string name="aa_{sid}">{_xml(label)}</string>')
        out.append(f'    <string-array name="aa_{sid}"><item>{_xml(en)}</item><item>{_xml(tr)}</item></string-array>')
    out.append("</resources>\n")
    return "\n".join(out)


def android(root, tools):
    man = os.path.join(root, "android/app/src/main/AndroidManifest.xml")
    if not os.path.exists(man):
        return
    s = open(man, encoding="utf-8").read()
    m = re.search(r'package="([^"]+)"', s)
    gradle = os.path.join(root, "android/app/build.gradle.kts")
    if not m and os.path.exists(gradle):
        m = re.search(r'applicationId\s*=\s*"([^"]+)"', open(gradle, encoding="utf-8").read())
    package = m.group(1) if m else ""
    if not package:
        print("app_actions: applicationId bulunamadı; shortcuts.xml yazılmadı")
        return
    res = os.path.join(root, "android/app/src/main/res")
    os.makedirs(os.path.join(res, "xml"), exist_ok=True)
    open(os.path.join(res, "xml/shortcuts.xml"), "w", encoding="utf-8").write(shortcuts_xml(package, tools))
    for d, i in (("values", 1), ("values-tr", 0)):
        os.makedirs(os.path.join(res, d), exist_ok=True)
        open(os.path.join(res, d, "app_actions.xml"), "w", encoding="utf-8").write(values_xml(tools, i))
    if "android.app.shortcuts" not in s:
        s = s.replace(
            "</activity>",
            '    <meta-data android:name="android.app.shortcuts" android:resource="@xml/shortcuts" />\n'
            '            <meta-data android:name="flutter_deeplinking_enabled" android:value="true" />\n'
            '            <intent-filter>\n'
            '                <action android:name="android.intent.action.VIEW" />\n'
            '                <category android:name="android.intent.category.DEFAULT" />\n'
            '                <category android:name="android.intent.category.BROWSABLE" />\n'
            f'                <data android:scheme="{SCHEME}" android:host="open" />\n'
            "            </intent-filter>\n        </activity>",
            1,
        )
        open(man, "w", encoding="utf-8").write(s)


def swift(tools):
    cases = "\n".join(f'        case t{i} = "{tid}"' for i, (tid, en, tr) in enumerate(tools))
    titles = "\n".join(f'            .t{i}: "{en}",' for i, (tid, en, tr) in enumerate(tools))
    return f"""// Üretildi: studio-core tool/app_actions.py — Siri App Shortcuts (iOS 16+).
// "Hey Siri, <uygulama> içinde <araç> aç". Seçim shared_preferences'ın anahtarına
// yazılır; Flutter tarafı açılışta ve ön plana dönüşte okur (lib/apps/app_shortcuts.dart).
import AppIntents
import Foundation

@available(iOS 16.0, *)
enum StudioTool: String, AppEnum {{
{cases}
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Tool")
    static var caseDisplayRepresentations: [StudioTool: DisplayRepresentation] = [
{titles}
    ]
}}

@available(iOS 16.0, *)
struct OpenStudioToolIntent: AppIntent {{
    static var title: LocalizedStringResource = "Open tool"
    static var openAppWhenRun = true
    @Parameter(title: "Tool") var tool: StudioTool
    func perform() async throws -> some IntentResult {{
        UserDefaults.standard.set(tool.rawValue, forKey: "flutter.pending_tool")
        return .result()
    }}
}}

@available(iOS 16.0, *)
struct StudioShortcuts: AppShortcutsProvider {{
    static var appShortcuts: [AppShortcut] {{
        AppShortcut(intent: OpenStudioToolIntent(), phrases: ["Open \\(\\.$tool) in \\(.applicationName)", "\\(.applicationName) \\(\\.$tool)"],
                    shortTitle: "Open tool", systemImageName: "square.grid.2x2")
    }}
}}
"""


RUBY_ADD = r"""
require 'xcodeproj'
proj = Xcodeproj::Project.open(ARGV[0])
app = proj.targets.find { |t| t.name == 'Runner' }
group = proj.main_group.find_subpath('Runner', false) || proj.main_group
unless app.source_build_phase.files_references.any? { |f| f.path && f.path.end_with?('StudioShortcuts.swift') }
  ref = group.files.find { |f| f.path == 'StudioShortcuts.swift' } || group.new_reference('StudioShortcuts.swift')
  app.add_file_references([ref])
  proj.save
  puts 'StudioShortcuts.swift Runner hedefine eklendi'
end
"""


def ios(root, tools):
    """Swift dosyasını yazar ve Runner hedefine ekler (macOS'ta CocoaPods ile gelen xcodeproj gem'i)."""
    import shutil, subprocess
    d = os.path.join(root, "ios/Runner")
    if not os.path.isdir(d):
        return
    open(os.path.join(d, "StudioShortcuts.swift"), "w", encoding="utf-8").write(swift(tools))
    proj = os.path.join(root, "ios/Runner.xcodeproj")
    if not shutil.which("ruby") or not os.path.isdir(proj):
        return
    r = subprocess.run(["ruby", "-e", RUBY_ADD, proj], capture_output=True, text=True)
    if r.returncode != 0:
        # xcodeproj gem yoksa (Linux) dosya derlemeye girmez; iOS derlemesi macOS'ta yapılır.
        print("app_actions: Xcode projesine eklenemedi:", (r.stderr or "").strip()[:200])
    else:
        print(r.stdout.strip())
