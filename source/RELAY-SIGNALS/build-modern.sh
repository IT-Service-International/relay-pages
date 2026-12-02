#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="$1"
ext="$out/Contents/PlugIns/RELAYSignals.appex"
mkdir -p "$ext/Contents/MacOS" "$ext/Contents/Resources" "$out/Contents/MacOS" "$out/Contents/Resources"
cp -X Lexicon.json "$ext/Contents/Resources/"
cp -X Lexicon.json "$out/Contents/Resources/"
python3 - "$out" "$ext" <<'PY'
import plistlib,sys,pathlib
for path,exe,bid,kind in [(sys.argv[1],"RELAYSignals","nl.n0hup.relay.signals.app","APPL"),(sys.argv[2],"RELAYSignalsExtension","nl.n0hup.relay.signals.app.extension","XPC!")]:
 d=dict(CFBundleExecutable=exe,CFBundleIdentifier=bid,CFBundleName="RELAY SIGNALS",CFBundleDisplayName="RELAY SIGNALS",CFBundlePackageType=kind,CFBundleShortVersionString="1.2.1",CFBundleVersion="4",LSMinimumSystemVersion="14.0",NSHighResolutionCapable=True)
 if kind=="XPC!":
  d.update(NSExtension=dict(NSExtensionPointIdentifier="com.apple.screensaver",NSExtensionPointVersion="1.0",NSExtensionPrincipalClass="RELAYExtension"),NSExtensionContextClass="ScreenSaverExtensionContext",SSEHasConfigureSheet=False,SSENeedsAnimationTimer=True,ScreenSaverViewControllerClass="RELAYViewController")
 with open(pathlib.Path(path)/"Contents/Info.plist","wb") as f: plistlib.dump(d,f)
PY
xcrun clang -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 -fobjc-arc -framework Cocoa -framework ScreenSaver RELAYSignals.m LexiconShuffle.m ModernExtension.m -o "$ext/Contents/MacOS/RELAYSignalsExtension"
xcrun clang -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 -fobjc-arc -framework Cocoa -framework ScreenSaver RELAYSignals.m LexiconShuffle.m PreviewMain.m -o "$out/Contents/MacOS/RELAYSignals"
ent="$(mktemp)"; trap 'rm -f "$ent"' EXIT
printf '%s' '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>com.apple.security.app-sandbox</key><true/></dict></plist>' > "$ent"
codesign --force --sign - --entitlements "$ent" "$ext"
codesign --force --sign - "$out"
codesign --verify --deep --strict "$out"
