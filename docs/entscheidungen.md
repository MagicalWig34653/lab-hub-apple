# Entscheidungen

| Datum | Entscheidung | Grund |
|---|---|---|
| 23.12.2026 | Volle Tests und Builds laufen auf GitHubs Macs bei jedem Branch-Push (pull_request nur für Forks), ohne Signierung und ohne Geheimnisse; je Branch bricht ein neuerer Push den alten Lauf ab. GitHub lässt je Konto höchstens 5 Mac-Jobs zugleich laufen. Am Mac nur noch die betroffenen Tests. `ci.yml` hat dafür zusätzlich die UI-Tests von DocsIOS. | Lino 23.12., Karte 0395B3C8. |
| 24.12.2026 | Karte 9F8C9902 (Lino 23.12. „Ja“): Das App-Symbol von docs ist das flache LAB-Docs-Zeichen der LAB-Familie, als PNGs in `Sources/Docs/Assets.xcassets` (iOS und Mac) und `Sources/Docs/Watch/Assets.xcassets` (Watch, sonst Warnung im Mac-Build; iOS zusätzlich dunkel; Mac und Watch kennen im Katalog keine dunkle Variante). Die Regel „kein App-Symbol“ aus M0 entfällt damit. | Eine Symbolfamilie für alle LAB-Apps; |
