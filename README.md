# Grandpa Survivors

A browser-based survivors-style game built with Flutter - a work in progress with terrible humour.

Survive for 15 minutes, then dodge the Giant Teen's projectile volleys, bike throws, and marked ground attacks to win.

At the 15-minute transition, Grandpa's run power-ups are replaced by an auto-lock rifle and a warplane that strikes every 8 seconds. If he falls during the boss fight, one last reserve of 50 elder rescuers rushes the Giant Teen and carries the fight to victory.

## Play online

https://gordongrahamtesting.github.io/survivors/

## Run locally

```bash
flutter run -d chrome
```

To build the web release:

```bash
flutter build web --release
```

For a debug-only final-boss run, start the web app with `flutter run -d web-server --web-port 5219`, then open `http://localhost:5219/?debugFinalBoss=1`. This begins at level 20 with a full sample loadout and immediately opens the boss briefing; the shortcut is disabled in release builds.

Pushes to `main` automatically build and deploy the web game to GitHub Pages.
