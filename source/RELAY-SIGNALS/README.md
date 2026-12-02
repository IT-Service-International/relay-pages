# n0hup // RELAY SIGNALS 1.2.1

Experimental native macOS screensaver, developed with AI assistance and tested on macOS 27.2.1 (Apple silicon, two displays). This is a source release, not a signed and notarized public installer.

Four scenes: Signal Paths (22 s), Terminal (22 s), System Status (22 s), Lexicon (300 s). Lexicon contains 500 English headwords, definitions, and German, Dutch, Azerbaijani and Russian equivalents. Words change every 11 seconds with shuffled cycles without repetition; distinct processes may have separate saved progress. No API keys, accounts, external network calls, or paid dependencies. The terminal text is a simulation; local metrics are not an internet reachability test.

## Build locally
Requires macOS, Xcode command-line tools and Python 3. Review the source before building and use a new empty output path.
```sh
./build-modern.sh "$HOME/Applications/RELAY SIGNALS.app"
```
Open the resulting application once. If it does not appear in the system picker, register the embedded extension:
```sh
pluginkit -a "$HOME/Applications/RELAY SIGNALS.app/Contents/PlugIns/RELAYSignals.appex"
```
Choose RELAY SIGNALS in System Settings > Wallpaper > Screen Saver > Other and select the desired idle time. A preview window also opens from the app (0 = auto, 1–4 = scenes, F = fullscreen, P = palette, Esc = exit).

The extension uses undocumented ScreenSaver interfaces described by Guillaume Louel's MIT-licensed AppexSaverMinimal: https://github.com/AerialScreensaver/AppexSaverMinimal. See THIRD-PARTY-LICENSE.txt. Framework behavior may change in future macOS releases. Local builds use ad-hoc signing. Do not disable Gatekeeper, SIP or other security mechanisms to run a downloaded build. Public installer distribution requires Developer ID signing and notarization.

## Tests
```sh
xcrun clang test-schedule.c -o /tmp/relay-schedule-test && /tmp/relay-schedule-test
xcrun clang -fobjc-arc -framework Foundation LexiconShuffle.m test-shuffle.m -o /tmp/relay-shuffle-test && /tmp/relay-shuffle-test
```

## Remove
Choose another system screensaver, unregister the extension with `pluginkit -r` and its path, then move the app to Trash. Free to use; provided as-is without warranty.
