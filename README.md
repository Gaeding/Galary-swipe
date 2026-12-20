# Galary-Swipe

Fotos aufräumen per Wisch, mit regelmäßiger Erinnerung.

Galary-Swipe zeigt dir ein Foto oder Video nach dem anderen. Nach rechts wischen
heißt behalten, nach links löschen, nach unten ziehen macht es rückgängig.
Gelöscht wird erst, wenn du deine Auswahl prüfst und bestätigst, und auch dann
landet alles zuerst 30 Tage im Android-Papierkorb.

**[Neueste Version herunterladen (Galary-Swipe.apk)](https://github.com/Gaeding/Galary-swipe/releases/latest/download/Galary-Swipe.apk)** · [Alle Releases](https://github.com/Gaeding/Galary-swipe/releases)

<table>
<tr>
<td width="33%"><img src="assets/screenshots/home.jpg" alt="Startseite mit Anzahl der noch durchzusehenden Dateien, Schnellfiltern und Alben"></td>
<td width="33%"><img src="assets/screenshots/swipe.jpg" alt="Eine Fotokarte zum Wischen mit Löschen-, Rückgängig- und Behalten-Knopf"></td>
<td width="33%"><img src="assets/screenshots/keep.jpg" alt="Eine Karte wird nach rechts gezogen und bekommt den Behalten-Stempel"></td>
</tr>
</table>

---

## Funktionen

- **Wischen:** rechts behalten, links löschen. Die Knöpfe unten gehen auch.
- **Erinnerungen:** Die App meldet sich in deinem Rhythmus (jede Woche, jeden Monat, alle 3 Monate oder eigene Tage) und zeigt dir nur die Fotos, die seit der letzten Runde dazugekommen sind, egal ob Kamera, Screenshots, WhatsApp oder Downloads.
- **Rückgängig:** Karte nach unten ziehen oder auf Rückgängig tippen.
- **Löschliste:** Nach links Gewischtes wird erst gesammelt. Du kannst es prüfen und einzelne Dateien doch behalten.
- **Zuletzt gelöscht:** Gelöschtes bleibt 30 Tage im Android-Papierkorb und lässt sich in der App wiederherstellen.
- **Alben und Filter:** nur Kamera, WhatsApp, Screenshots, Videos oder große Dateien.
- **Pause:** Der Fortschritt wird nach jedem Wisch gespeichert.
- **Deutsch und Englisch:** Sprache in den Einstellungen wählbar (Systemsprache, Deutsch, English).
- **Offline:** kein Konto, keine Werbung, keine Internet-Berechtigung.

---

## Installieren

APK vom [neuesten Release](https://github.com/Gaeding/Galary-swipe/releases/latest) aufs Handy laden und öffnen. Android fragt eventuell, ob der Browser Apps installieren darf, und Play Protect möchte die App prüfen. Beides zulassen.

Neue Versionen lassen sich direkt als Update über die installierte App installieren.

---

## Entwicklung

Flutter · Dart · Kotlin · Android MediaStore. Benötigt Flutter 3.41 oder neuer und ein Android-Handy ab Android 8.0.

```bash
flutter pub get
flutter run --profile
flutter test
```

Texte stehen in `lib/l10n/app_de.arb` und `lib/l10n/app_en.arb`. Neue Texte immer in beide Dateien eintragen.

Wie die App intern aufgebaut ist, steht in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Neues Release

Version in `pubspec.yaml` erhöhen (z. B. `1.0.1+2`) und in `main` mergen. GitHub Actions baut dann die APK und legt automatisch das Release `v1.0.1` mit `Galary-Swipe.apk` an.

Die APK ist mit einem festen Entwicklungs-Schlüssel (`android/app/dev-signing.keystore`) signiert, damit Updates funktionieren. Für den Play Store kommt ein eigener Schlüssel über `android/key.properties` dazu, der nicht ins Repo gehört.

---

## Lizenz

MIT, siehe [LICENSE](LICENSE). Die Schriften Geist und Bricolage Grotesque stehen unter der SIL Open Font License (siehe `assets/fonts`).
