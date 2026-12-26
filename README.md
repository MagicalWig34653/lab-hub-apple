# lab-hub-apple

Native Apple-Apps der LAB-Hub-Produktfamilie (Hub: `lab-hub`). Heute: die App **docs** (DMS-Modul) für iPhone, iPad, Mac und Watch; visionOS und tvOS sind im Schnitt vorbereitet. Status: leere Hülle (APP-M0), Anmeldung und Scanner folgen in APP-M1.

- `Packages/LabHubClient`: Hub-Adresse, Gerätesitzung, Anmeldestand (gemeinsam für alle Modul-Apps)
- `Packages/LabHubDesign`: Laborglas für alle Modul-Apps (`docs`, `invoice`): Farben hell/dunkel (`HubPalette`), Überschriftenschrift National Park (`HubType`), Bewegung (`HubMotion`), Hauptknopf und Eingabefeld (`hubPrimaryButton()`, `hubField()`)
- `Sources/Docs/*`: die App
- `project.yml`: XcodeGen-Definition; `LabHubApple.xcodeproj` wird daraus erzeugt und ist eingecheckt
- Aufbau und Entscheidungen: [docs/AUFBAU.md](docs/AUFBAU.md)

```sh
xcodegen generate
(cd Packages/LabHubClient && swift test --build-system native)
(cd Packages/LabHubDesign && swift test --build-system native)
```

Voraussetzungen: Xcode 27, XcodeGen. Code und Bezeichner Englisch, Oberflächentexte Deutsch. Lizenz: AGPL-3.0-or-later wie der Hub.
