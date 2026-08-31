# Grid Overlay

Eine kleine macOS-App, die ein transparentes Gitternetz über alle anderen
Programme legt. Das Overlay ist **klick-durchlässig** – du bedienst ganz normal
die Anwendung dahinter weiter, das Gitter liegt nur optisch darüber.

Gesteuert wird alles über ein Icon in der Menüleiste (kein Dock-Icon).

## Bauen

```bash
./build.sh
```

Ergebnis: `build/Grid Overlay.app`. Voraussetzung ist Xcode oder die Command
Line Tools (`xcode-select --install`) für `swiftc`.

## Starten

```bash
open "build/Grid Overlay.app"
```

Oder die `.app` nach `/Programme` ziehen und doppelklicken.

## Bedienung

Menüleisten-Icon anklicken:

- **Raster anzeigen** – Overlay an/aus
- **Fein / Mittel / Grob** – Rasterweite (25 / 50 / 100 px, Deckkraft 8 / 15 / 25 %)
- **Beenden**

Auswahl und An/Aus werden gemerkt und sind nach dem nächsten Start wieder aktiv.

## Weitergeben

Die App ist nicht bei Apple signiert. Auf einem fremden Mac lässt sie sich beim
ersten Start so öffnen:

- **Rechtsklick auf die App → „Öffnen"** und den Hinweis bestätigen, oder
- im Terminal:

  ```bash
  xattr -dr com.apple.quarantine "/Pfad/zu/Grid Overlay.app"
  ```

## Hinweis

Das Overlay liegt auf einem sehr hohen Fenster-Level und deckt daher auch die
Menüleiste mit ab (die Linien sind dort nur schwach sichtbar). Wenn das stört:
in `Sources/main.swift` `level = .screenSaver` auf `level = .floating` ändern und
neu bauen – dann bleibt die Menüleiste frei, Vollbild-Apps können das Gitter
aber überdecken.
