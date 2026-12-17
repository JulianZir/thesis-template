---
name: sync
description: Gleicht paper/ mit Overleaf ab, kompiliert, committet und lädt hoch. Am Anfang und am Ende eines Arbeitsblocks und vor jeder Arbeit am Text.
---

1. `git status --short`. Uncommittete Änderungen in `paper/` zuerst committen.
2. `sh tools/sync.sh pull`.
   - Bei einem Konflikt: die betroffenen Stellen mit beiden Fassungen zeigen und fragen, welche gilt. Nie selbst entscheiden.
   - „No Overleaf project connected“: Schritte 2 und 5 entfallen.
3. `sh tools/compile.sh`. Bei einem Fehler: Datei, Zeile und Ursache nennen. Textstellen nicht ohne Ja ändern.
4. Committen, was zusammengehört: ein Commit für den ganzen Block, mit einer Nachricht, die den Inhalt nennt. Nur die eigenen Dateien hinzufügen, kein `git add -A`.
5. `sh tools/sync.sh push`.
6. Falls ein Remote `origin` existiert: `git push origin HEAD`. Dasselbe für `internal/`, wenn sich dort etwas geändert hat.

Melde in zwei bis drei Zeilen: was aus Overleaf kam, ob es kompiliert, was hochgeladen ist. Kommentiere den neuen Text nicht.
