# Aufbau und Entscheidungen (APP-M0)

Plan und Meilensteine: `docs/APP-DMS.md` im Hub-Repository (`lab-hub`). Dieses Repository enthält nur Code.

## Schnitt

| Teil | Inhalt | Plattformen |
| --- | --- | --- |
| `Packages/LabHubClient` | Hub-Adresse (`HubAddress`), Gerätesitzung (`DeviceSession`, `TokenStore`), Anmeldestand; ohne UI, ohne Modulbezug | iOS, macOS, watchOS, visionOS, tvOS |
| `Packages/LabHubDesign` | Laborglas: Farben hell/dunkel (`HubPalette`, mit Kontrastprüfung), Schrift (`HubType`), Bewegung (`HubMotion`), Knopf und Feld | iOS, macOS, watchOS, visionOS, tvOS |
| `Sources/Docs/Shared` | SwiftUI-App „docs“ für iPhone, iPad und Mac | iOS, macOS (später visionOS, tvOS) |
| `Sources/Docs/Mac` | nur Mac (Entitlements, später Fenster/Menüs) | macOS |
| `Sources/Docs/Watch` | Watch-App, in die iOS-App eingebettet | watchOS |

Neue Plattform (visionOS, tvOS): ein Ziel in `project.yml` mit `Sources/Docs/Shared` plus eigenem Ordner `Sources/Docs/<Plattform>`; die Pakete deklarieren die Plattformen schon und werden in der CI dafür gebaut.
Neue Modul-App (invoice): eigene Ziele und `Sources/<Modul>`, dieselben Pakete.

## Entscheidungen (6.12.2026)

- Ein Repository für alle nativen Hub-Apps mit gemeinsamen Paketen (Vorschlag in `APP-DMS.md` Abschnitt 7, Muster `todo-apple`, `timetrack-apple`: ein öffentliches Repository je Produkt, XcodeGen, eingechecktes Projekt).
- Bundle-ID `de.linolaske.labhub.docs` für iPhone, iPad und Mac (Universal Purchase wie bei Todo und Timetrack), Watch `de.linolaske.labhub.docs.watchkitapp`, Tests `…uitests`. Präfix `de.linolaske.labhub`, weil künftige Modul-Apps (`…labhub.invoice`) denselben Präfix tragen.
- Anzeigename „docs“ (Modulname der Produktfamilie, ROADMAP ST6). Ein längerer Store-Name ist Sache der Veröffentlichung.
- Mindestsysteme OS 27 wie die anderen Apps; Team wie in Timetrack.
- CI wie `timetrack-apple`: XcodeGen-Abgleich, Paket-Tests, ungesignierte Builds je App-Schema auf dem gehosteten Xcode-27-Runner (`APPLE_RUNNER` überschreibbar).
- Kein TestFlight, keine Veröffentlichung in M0. App-Symbol: `Sources/Docs/Assets.xcassets` und `Sources/Docs/Watch/Assets.xcassets` (flaches LAB-Docs-Zeichen).
