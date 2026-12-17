# Overleaf verbinden (für Claude)

Overleaf bekommt nur den Ordner `paper/`. Die Verbindung läuft über die Git-Anbindung von Overleaf.

1. **Instanz der eigenen Uni ist der Standard**, Anmeldung mit dem Uni-Konto:
   - TU Dresden: `https://tex.zih.tu-dresden.de` (ZIH). Die Git-Anbindung funktioniert dort.
   - Andere Uni: auf den Seiten des Rechenzentrums nach „Overleaf“ oder „ShareLaTeX“ suchen und die Adresse mit Link zeigen. Prüfen, ob es im Projekt einen Menüpunkt „Git“ gibt.
   - Nur wenn es keine Uni-Instanz gibt: overleaf.com. Dort ist die Git-Anbindung kostenpflichtig, manche Unis haben aber eine Lizenz.
   - Gibt es keine Git-Anbindung: Die Person lädt `paper/` als ZIP hoch und herunter, `tools/sync.sh` entfällt.
2. Die Person legt in Overleaf ein Projekt an und öffnet dort im Menü „Git“. Sie bekommt eine Adresse und erstellt einen Token. Tokens laufen ab (auf overleaf.com nach einem Jahr), das Ablaufdatum in `internal/DECISIONS.md` unter „Offen“ notieren, nie den Token selbst.
3. Die Person führt selbst im Terminal aus (Adresse **ohne** Token):
   `git remote add overleaf <Adresse>`
   `git ls-remote overleaf`
   Dabei fragt Git nach Benutzername (laut Anzeige in Overleaf, meist `git`) und Passwort (der Token). Der Token wird gespeichert in:
   - macOS: Schlüsselbund (`git config --global credential.helper osxkeychain`)
   - Windows: Anmeldeinformationsverwaltung, über den „Git Credential Manager“ aus Git for Windows
   - Linux/WSL: je nach System `libsecret` oder Git Credential Manager; nicht `store`, das speichert im Klartext
4. Erster Abgleich:
   - Overleaf-Projekt ist neu und leer: `sh tools/sync.sh init`, dann `push`. Das ersetzt den Inhalt in Overleaf, deshalb vorher nachsehen, was dort liegt.
   - Text liegt schon in Overleaf: `sh tools/sync.sh import`. Das ersetzt `paper/`, deshalb vorher fragen und committen.
5. In Overleaf kompilieren lassen (Menü: pdfLaTeX).

## Warum ein eigenes Skript?

- `git subtree` scheiterte in der Praxis beim Hochladen und erzeugt bei jedem Abgleich zusätzliche Commits. Mit `sync.sh` kommen Änderungen aus Overleaf als normale Änderungen an, mehrere zusammen ergeben einen Commit.
- Overleaf erstellt das Literaturverzeichnis mit `biber`. In Claudes abgeschirmter Umgebung läuft `biber` oft nicht. `tools/compile.sh` nimmt dann automatisch `bibtex`, in Overleaf ändert sich nichts.
