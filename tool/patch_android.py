"""Ajusta el proyecto Android que genera `flutter create` (se ejecuta en CI).

- Nombre visible "DidacCine Quiz" e identificador app.didaccine.quiz
- Permiso de Internet
- ID de aplicación de AdMob (por defecto, el de pruebas de Google)
- Enlace de vuelta para el inicio de sesión con Google/Apple
- minSdk 23 (requisito de los anuncios)
- Reglas de R8 para que no elimine la base de datos interna de WorkManager
  (la usa la librería de anuncios; sin esto la app se cierra al abrir)
"""
from __future__ import annotations

import os
import re
import shutil
import sys
from pathlib import Path

APP = Path(sys.argv[1] if len(sys.argv) > 1 else "app")
ROOT = Path(__file__).resolve().parent.parent
ADMOB_APP_ID = os.environ.get("ADMOB_APP_ID") or "ca-app-pub-3940256099942544~3347511713"

manifest = APP / "android/app/src/main/AndroidManifest.xml"
m = manifest.read_text(encoding="utf-8")

if "android.permission.POST_NOTIFICATIONS" not in m:
    m = m.replace("<application", '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n    <application', 1)

if "android.permission.INTERNET" not in m:
    m = m.replace("<application", '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)

m = re.sub(r'android:label="[^"]*"', 'android:label="DidacCine Quiz"', m, count=1)

if "com.google.android.gms.ads.APPLICATION_ID" not in m:
    m = re.sub(
        r"(<application[^>]*>)",
        r'\1\n        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" '
        f'android:value="{ADMOB_APP_ID}"/>',
        m,
        count=1,
    )

if "login-callback" not in m:
    deep_link = """
            <intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="com.didacquiz.app" android:host="login-callback"/>
            </intent-filter>
        </activity>"""
    m = m.replace("</activity>", deep_link, 1)

manifest.write_text(m, encoding="utf-8")

PROGUARD = """# DidacCine Quiz: evitar que R8 elimine clases generadas por Room/WorkManager
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.room.** { *; }
-keep class androidx.startup.** { *; }
-dontwarn androidx.work.**
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.reflect.TypeToken
-keep class * extends com.google.gson.reflect.TypeToken
"""
(APP / "android/app/proguard-rules.pro").write_text(PROGUARD, encoding="utf-8")

for name in ("build.gradle.kts", "build.gradle"):
    gradle = APP / "android/app" / name
    if not gradle.exists():
        continue
    g = gradle.read_text(encoding="utf-8")
    g = re.sub(r'applicationId\s*=?\s*"[^"]+"', 'applicationId = "app.didaccine.quiz"', g)
    g = re.sub(r"minSdk(Version)?\s*=?\s*flutter\.minSdkVersion", "minSdk = 23", g)
    if "proguard-rules.pro" not in g:
        if name.endswith(".kts"):
            rule = ('proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), '
                    '"proguard-rules.pro")')
        else:
            rule = "proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'"
        g = re.sub(r"(release\s*\{)", r"\1\n            " + rule, g, count=1)
    # flutter_local_notifications necesita «desugaring» de las librerías de Java.
    if "isCoreLibraryDesugaringEnabled" not in g and "coreLibraryDesugaringEnabled" not in g:
        if name.endswith(".kts"):
            g = re.sub(r"(compileOptions\s*\{)", r"\1\n        isCoreLibraryDesugaringEnabled = true", g, count=1)
            g += '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n}\n'
        else:
            g = re.sub(r"(compileOptions\s*\{)", r"\1\n        coreLibraryDesugaringEnabled true", g, count=1)
            g += "\n\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.5'\n}\n"
    # Firma estable: sin ella cada compilación usa una clave distinta y Android
    # rechaza instalar una versión nueva sobre la anterior.
    if "ci-debug.keystore" not in g:
        shutil.copy(ROOT / "tool/didac-quiz-debug.keystore", APP / "android/app/ci-debug.keystore")
        if name.endswith(".kts"):
            block = """signingConfigs {
        getByName("debug") {
            storeFile = file("ci-debug.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
        create("release") {
            storeFile = file("release.jks")
            storePassword = System.getenv("RELEASE_STORE_PASSWORD")
            keyAlias = System.getenv("RELEASE_KEY_ALIAS")
            keyPassword = System.getenv("RELEASE_STORE_PASSWORD")
        }
    }
    buildTypes {"""
        else:
            block = """signingConfigs {
        debug {
            storeFile file('ci-debug.keystore')
            storePassword 'android'
            keyAlias 'androiddebugkey'
            keyPassword 'android'
        }
        release {
            storeFile file('release.jks')
            storePassword System.getenv("RELEASE_STORE_PASSWORD")
            keyAlias System.getenv("RELEASE_KEY_ALIAS")
            keyPassword System.getenv("RELEASE_STORE_PASSWORD")
        }
    }
    buildTypes {"""
        g = re.sub(r"buildTypes\s*\{", lambda m_: block, g, count=1)
    # La versión release se firma con la clave de lanzamiento solo cuando la compilación
    # recibe RELEASE_STORE_PASSWORD (paquete para Google Play); si no, con la de depuración.
    if "RELEASE_STORE_PASSWORD\") != null" not in g:
        if name.endswith(".kts"):
            g = g.replace('signingConfig = signingConfigs.getByName("debug")',
                          'signingConfig = if (System.getenv("RELEASE_STORE_PASSWORD") != null) '
                          'signingConfigs.getByName("release") else signingConfigs.getByName("debug")')
        else:
            g = g.replace("signingConfig signingConfigs.debug",
                          'signingConfig System.getenv("RELEASE_STORE_PASSWORD") != null ? '
                          "signingConfigs.release : signingConfigs.debug")
    gradle.write_text(g, encoding="utf-8")
    print(f"Ajustado {gradle}")

# Icono de la app (claqueta dorada), en lugar del icono por defecto de Flutter.
ICONS = ROOT / "tool/icons"
RES = APP / "android/app/src/main/res"
if ICONS.exists():
    for src in ICONS.rglob("*"):
        if src.is_file():
            dst = RES / src.relative_to(ICONS)
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(src, dst)
    print("Iconos de la app copiados")

# El lint de release de algunos plugins (image_picker) se cae con un error interno
# de la herramienta (NoSuchMethodError en JavaDocParser) y tumba toda la APK.
for name in ("build.gradle.kts", "build.gradle"):
    root_gradle = APP / "android" / name
    if not root_gradle.exists():
        continue
    rg = root_gradle.read_text(encoding="utf-8")
    if "lintVital" in rg:
        break
    if name.endswith(".kts"):
        rg += """

subprojects {
    tasks.configureEach {
        if (name.startsWith("lintVital") || name == "lintAnalyzeRelease") {
            enabled = false
        }
    }
}
"""
    else:
        rg += """

subprojects {
    tasks.configureEach { task ->
        if (task.name.startsWith("lintVital") || task.name == "lintAnalyzeRelease") {
            task.enabled = false
        }
    }
}
"""
    root_gradle.write_text(rg, encoding="utf-8")
    print(f"Lint de release desactivado en {root_gradle}")
    break

print("AndroidManifest ajustado")
