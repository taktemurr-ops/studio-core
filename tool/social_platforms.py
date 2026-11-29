#!/usr/bin/env python3
"""Sosyal özelliklerin yerel ayarları (merkez CI'ında `flutter create` ve
tool/patch_platforms.py'den sonra, merkez kökünde çalıştırılır):

    python ../studio-core/tool/social_platforms.py     # ya da pub önbelleğindeki yol

Android (android/app/src/main/AndroidManifest.xml, ana etkinlik):
  * Davet bağlantıları: https://<alan>/m/... /a/... /f/... (App Links,
    autoVerify; alan doğrulaması firebase/hosting/public/.well-known/assetlinks.json)
  * Yedek özel şema: gs100://open/m/<oyun>/<KOD> (tarayıcı sayfasındaki "Uygulamada aç")
  * Yakında oyna: Wi-Fi yayını için CHANGE_WIFI_MULTICAST_STATE ve ACCESS_WIFI_STATE
iOS (ios/Runner/Info.plist, Runner.entitlements):
  * NSLocalNetworkUsageDescription (yerel ağ izni metni, iOS 14+)
  * Özel şema gs100 ve Firebase Google girişi için kodlanmış uygulama kimliği şeması
    (FIREBASE_IOS_APP_ID ortam değişkeni verilmişse)
  * IOS_ASSOCIATED_DOMAINS=true ise applinks:<alan> (Universal Links), AUTH_APPLE=true ise
    Apple ile Giriş yetkisi (ikisi de uygulama kimliğinde yetenek açık olmalı)

Alan: SOCIAL_LINK_BASE (https://ornek.web.app) ya da FIREBASE_PROJECT_ID'den
https://<proje>.web.app. İkisi de yoksa yalnız özel şema ve yerel ağ eklenir.
Her adım idempotenttir (iki kez çalışınca değişiklik yapmaz).
"""
import os
import re
import sys
from urllib.parse import urlparse


def host():
    base = os.environ.get("SOCIAL_LINK_BASE", "").strip()
    if not base and os.environ.get("FIREBASE_PROJECT_ID", "").strip():
        base = "https://%s.web.app" % os.environ["FIREBASE_PROJECT_ID"].strip()
    return urlparse(base).netloc if base else ""


def read(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def write(p, s):
    with open(p, "w", encoding="utf-8") as f:
        f.write(s)


def android(root, h):
    man = os.path.join(root, "android/app/src/main/AndroidManifest.xml")
    if not os.path.exists(man):
        return False
    s = read(man)
    changed = False
    for perm in ("android.permission.ACCESS_WIFI_STATE", "android.permission.CHANGE_WIFI_MULTICAST_STATE"):
        if perm not in s:
            s = s.replace("<application", '<uses-permission android:name="%s"/>\n    <application' % perm, 1)
            changed = True
    if "gs100-social" not in s:
        filters = [
            '            <!-- gs100-social: davet bağlantıları -->',
            '            <intent-filter>',
            '                <action android:name="android.intent.action.VIEW"/>',
            '                <category android:name="android.intent.category.DEFAULT"/>',
            '                <category android:name="android.intent.category.BROWSABLE"/>',
            '                <data android:scheme="gs100"/>',
            '            </intent-filter>',
        ]
        if h:
            filters += [
                '            <intent-filter android:autoVerify="true">',
                '                <action android:name="android.intent.action.VIEW"/>',
                '                <category android:name="android.intent.category.DEFAULT"/>',
                '                <category android:name="android.intent.category.BROWSABLE"/>',
                '                <data android:scheme="https" android:host="%s"/>' % h,
                '                <data android:pathPrefix="/m/"/>',
                '                <data android:pathPrefix="/a/"/>',
                '                <data android:pathPrefix="/f/"/>',
                '            </intent-filter>',
            ]
        # Ana etkinliğin (MAIN/LAUNCHER) kapanışından önce.
        m = re.search(r'(<activity[^>]*android:name="\.MainActivity"[\s\S]*?)(\n\s*</activity>)', s)
        if not m:
            print("social_platforms: MainActivity bulunamadı", file=sys.stderr)
            return False
        s = s[: m.end(1)] + "\n" + "\n".join(filters) + s[m.end(1):]
        changed = True
    if changed:
        write(man, s)
    return changed


def _plist_add(s, key, xml):
    if "<key>%s</key>" % key in s:
        return s, False
    i = s.rfind("</dict>")
    return s[:i] + "\t<key>%s</key>\n%s\n" % (key, xml) + s[i:], True


def ios(root, h):
    pl = os.path.join(root, "ios/Runner/Info.plist")
    if not os.path.exists(pl):
        return False
    s = read(pl)
    changed = False
    s, c = _plist_add(
        s,
        "NSLocalNetworkUsageDescription",
        "\t<string>Yakındaki oyuncularla aynı Wi-Fi üzerinden internetsiz oynamak ve telefonu televizyon kumandası olarak kullanmak için. / To play with people on the same Wi-Fi without internet and to use your phone as a TV remote.</string>",
    )
    changed |= c
    schemes = ["gs100"]
    ios_app = os.environ.get("FIREBASE_IOS_APP_ID", "").strip()
    if ios_app:
        # Firebase signInWithProvider (Google) dönüş şeması: app-1-123-ios-abc
        schemes.append("app-" + ios_app.replace(":", "-"))
    if "<key>CFBundleURLTypes</key>" not in s:
        items = "".join("\t\t\t\t<string>%s</string>\n" % x for x in schemes)
        s, c = _plist_add(
            s,
            "CFBundleURLTypes",
            "\t<array>\n\t\t<dict>\n\t\t\t<key>CFBundleURLSchemes</key>\n\t\t\t<array>\n%s\t\t\t</array>\n\t\t</dict>\n\t</array>" % items,
        )
        changed |= c
    else:
        for x in schemes:
            if "<string>%s</string>" % x not in s:
                s = s.replace("<key>CFBundleURLSchemes</key>\n\t\t\t<array>", "<key>CFBundleURLSchemes</key>\n\t\t\t<array>\n\t\t\t\t<string>%s</string>" % x, 1)
                changed = True
    if changed:
        write(pl, s)
    ent = os.path.join(root, "ios/Runner/Runner.entitlements")
    want = []
    # Yetkiler yalnız profilde açıksa eklenir (yoksa imzalama bozulur): bkz. ek6_kullanici.md.
    if h and os.environ.get("IOS_ASSOCIATED_DOMAINS", "").lower() == "true":
        want.append(("com.apple.developer.associated-domains", "\t<array>\n\t\t<string>applinks:%s</string>\n\t</array>" % h))
    if os.environ.get("AUTH_APPLE", "").lower() == "true":
        want.append(("com.apple.developer.applesignin", "\t<array>\n\t\t<string>Default</string>\n\t</array>"))
    if want:
        e = read(ent) if os.path.exists(ent) else (
            '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" '
            '"http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0">\n<dict>\n</dict>\n</plist>\n')
        e0 = e
        for k, v in want:
            e, _ = _plist_add(e, k, v)
        if e != e0:
            write(ent, e)
            changed = True
            # Xcode projesine yetki dosyası bağlanır (yoksa).
            pbx = os.path.join(root, "ios/Runner.xcodeproj/project.pbxproj")
            if os.path.exists(pbx):
                p = read(pbx)
                if "CODE_SIGN_ENTITLEMENTS" not in p:
                    p = re.sub(r"PRODUCT_BUNDLE_IDENTIFIER = (?![^;]*RunnerTests)",
                               "CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\n\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = ", p)
                    write(pbx, p)
    return changed


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    h = host()
    a = android(root, h)
    i = ios(root, h)
    print("social_platforms: alan=%s android=%s ios=%s" % (h or "-", a, i))


if __name__ == "__main__":
    main()
