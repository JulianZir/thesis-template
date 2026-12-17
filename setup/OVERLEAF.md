# Overleaf verbinden (für Claude)

Overleaf bekommt nur den Ordner `paper/`. Die Verbindung läuft über die Git-Anbindung von Overleaf.

1. **Welche Instanz?** Viele Unis haben eine eigene, oft mit kostenloser Git-Anbindung. Auf overleaf.com braucht die Git-Anbindung ein bezahltes Konto. Zuerst prüfen. Ohne Git-Anbindung: die Person lädt `paper/` als ZIP hoch und herunter, `tools/sync.sh` entfällt.
2. Die Person legt in Overleaf ein Projekt an und öffnet dort im Menü „Git“. Sie bekommt eine Adresse und erstellt einen Token.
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
