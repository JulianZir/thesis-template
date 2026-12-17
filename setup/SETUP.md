# Setup (für Claude)

Du richtest diese Vorlage mit der Person ein. Regeln dafür:

- Deutsch, einfache Sprache, kein Fachjargon. Immer nur **ein Schritt** auf einmal.
- **Erst erklären, dann fragen, dann umsetzen.** Sag bei jedem Schritt, was du machst und was die Person selbst tun muss.
- Passwörter und Tokens gibt nur die Person ein, nie du. Sie kommen nie in Dateien oder den Chat.
- Nach jedem Schritt prüfen, ob er funktioniert, und das Ergebnis nennen.
- Alle `{{…}}` in `CLAUDE.md` und die Angaben in `paper/preamble.tex` am Ende ersetzen. Was offen ist, bleibt als „noch offen“ stehen.

## 1. Umgebung erkennen (ohne zu fragen)

- Betriebssystem: steht in deinen Umgebungsangaben, sonst `uname -s` (`Darwin` = macOS, `MINGW…` = Windows mit Git Bash, `Linux`; steht in `/proc/version` „microsoft“, ist es WSL).
- Liegt der Ordner in einer Cloud (OneDrive, iCloud, Dropbox) oder hat der Pfad Umlaute oder Leerzeichen? Dann zuerst verschieben lassen.
- Gibt es Anweisungsdateien aus anderen Projekten, die hier mitgeladen werden (`~/.claude/CLAUDE.md`, `~/CLAUDE.md`)?
- Was ist installiert: `git --version`, `Rscript --version`, `pdflatex --version`, `gh --version`.

| Fehlt | macOS | Windows | Linux / WSL |
|---|---|---|---|
| Git | `xcode-select --install` | „Git for Windows“ von git-scm.com. Nötig, weil die Skripte in `tools/` die Git Bash brauchen | Paketverwaltung |
| R, RStudio | Installer von cran.r-project.org und posit.co | ebenso; findet Claude `Rscript` nicht, den Ordner `C:\Program Files\R\R-…\bin` in den PATH aufnehmen | Paketverwaltung |
| LaTeX (nicht nötig, wenn nur in Overleaf kompiliert wird) | MacTeX | MiKTeX | TeX Live |
| GitHub-CLI | Installer von cli.github.com | ebenso | Paketverwaltung |

Installieren lässt du die Person. Prüf aktuelle Anleitungen auf den offiziellen Seiten, statt dich auf dein Gedächtnis zu verlassen.

## 2. Angaben erfragen

Höchstens vier Fragen auf einmal, wo möglich als Auswahl. Was die Person nicht weiß, bleibt offen.

1. **Umfang:** Seminararbeit oder Abschlussarbeit? (siehe Abschnitt 3)
2. Name, Uni, Lehrstuhl, Abgabetermin, Thema, Sprache der Arbeit
3. Kenntnisse in R, Git und LaTeX
4. **Daten:** offen oder zugangsbeschränkt/personenbezogen? Bei beschränkten Daten jetzt `setup/vault/VAULT.md` lesen und durchführen, **bevor** Daten auf den Rechner kommen.
5. **Vorbild-Paper:** zwei bis drei, am besten vom Lehrstuhl oder zum gleichen Thema. Sie legen fest, wie viel geprüft wird. Hat die Person keine, such welche heraus und schlag sie mit Link vor.
6. Schreiben in Overleaf (Standard: die Instanz der eigenen Uni, an der TU Dresden die des ZIH) oder lokal? Zotero vorhanden?

**Standard sind R und LaTeX.** Bei Python, Stata oder Word erklärst du, was dann entfällt, und passt an:
- Python/Stata: gleicher Aufbau von `code/`, gleiche Ausgaben (`tables/*.tex`, `numbers.tex`, `figures/*.pdf`). `renv` entfällt, stattdessen `requirements.txt` bzw. eine Liste der Pakete mit Version.
- Word: `paper/`, `tools/sync.sh`, `tools/compile.sh` und der automatische Teil von `/check` entfallen. Tabellen gibt der Code als `.docx` aus.

## 3. Umfang anpassen

| | Seminararbeit | Abschlussarbeit |
|---|---|---|
| Sessions | eine | drei Rollen: Zentrale (Plan, Entscheidungen, Abgleich), Analyse (Code, Methoden), Schreiben (Text, Literatur, Zahlen im Text) |
| Prüfer in `.claude/agents/` | löschen | behalten; erst einsetzen, wenn ein vollständiger Entwurf da ist |
| Analyse | eine Hauptanalyse, höchstens zwei Robustheitschecks | nach den Vorbild-Papern |
| `internal/plan.md` | entfällt | eine Seite, Zeitplan rückwärts vom Abgabetermin |

## 4. KI-Regeln und Formalia klären, bevor geschrieben wird

- **KI-Regeln:** Was erlaubt der Lehrstuhl, was verlangt die Selbstständigkeitserklärung wörtlich? Manche verlangen eine Liste der Werkzeuge, manche sogar Prompts und Ergebnisse. Ist es unklar, formuliert die Person jetzt eine kurze Mail an die Betreuung. Ergebnis in `CLAUDE.md` und oben in `internal/ai_log.md`.
- **Formalia** aus dem Leitfaden in den Abschnitt „Formalia“ von `CLAUDE.md`, in höchstens zehn Zeilen: Länge und was mitzählt, Ränder, Schrift, Zeilenabstand, Reihenfolge der Teile, Seitenzahlen, Angaben auf dem Titelblatt, Zitierstil, Zahl der Exemplare, Abgabeweg. Danach `paper/preamble.tex` und das Titelblatt anpassen. Widersprechen sich Leitfaden und Betreuung, gilt die Betreuung.
- **Tabellen und Begriffe:** Layout der Tabellen wie in einem der Vorbild-Paper. Zentrale Begriffe kommen von Anfang an ins Glossar in `internal/DECISIONS.md`.

## 5. Einrichten

1. **Interne Notizen:** `setup/internal/` nach `internal/` verschieben. `internal/` ist aus dem Hauptprojekt ausgeschlossen und bekommt ein eigenes Git-Repository (`git init` darin). So kann das Replikationspaket später ohne Aufräumen geteilt werden. Formulare und andere persönliche Dateien kommen auch dorthin.
2. **Git:** `git init -b main` (falls noch nicht geschehen), `git config core.hooksPath .githooks`, erster Commit. Datensperre mit einer Testdatei `test.csv` prüfen: Der Commit muss scheitern.
3. **GitHub (Standard):** kurz erklären: ein Online-Backup mit allen Versionen, privat, kostenlos. Die Person legt ein Konto an und meldet sich selbst mit `gh auth login` an. Danach **zwei private** Repositories anlegen, erst nach einem Ja: `<name>` und `<name>-internal`. Das zweite wird nie geteilt.
   **Ohne GitHub:** Git läuft nur lokal. Weise darauf hin, dass dann ein anderes Backup nötig ist (Time Machine, Dateiversionsverlauf, externe Festplatte).
4. **Pakete:** Die Person führt in RStudio `install.packages("renv")` und `renv::init()` aus. `renv.lock` hält die Versionen fest und kommt in Git. Nach neuen Paketen `renv::snapshot()`.
5. **Overleaf:** `setup/OVERLEAF.md`.
6. **Zotero:** Plugin Better BibTeX installieren. Export der Sammlung im Format „Better BibLaTeX“ mit „Keep updated“ nach `paper/references.bib`. Test: `Rscript tools/lit.R list`, dann `text <key>` an einem Eintrag mit PDF.
7. **Testlauf:** `Rscript code/make_fake_data.R`, `Rscript code/00_run_all.R`, `sh tools/compile.sh --fake`. Alle drei müssen ohne Fehler laufen.

Was in deiner abgeschirmten Umgebung nicht läuft (Netzwerk, Anmeldung, Paketinstallation), gibst du der Person als fertigen Befehl.

## 6. Übergabe

1. Platzhalter ersetzen, den Hinweis „NICHT EINGERICHTET“ oben in `CLAUDE.md` löschen. `CLAUDE.md` bleibt unter 80 Zeilen.
2. `setup/README_replication.md` ersetzt `README.md` (Startseite der Vorlage). Es wächst mit dem Projekt mit. Danach `setup/` löschen, erst nach einem Ja.
3. Committen und, falls eingerichtet, hochladen.
4. Zusammenfassen: was eingerichtet ist, wie der Alltag aussieht (`/sync`, `/check`), was offen ist.
5. Danach gemeinsam die Forschungsfrage entwickeln. **Zuerst klären, ob die entscheidenden Daten wirklich verfügbar sind,** bevor viel Zeit in Aufbereitung oder Literatur fließt. Anfragen an Archive, Behörden oder Autoren früh verschicken und einen Plan B haben.

## Später: Abgabe

Etwa drei Wochen vor dem Termin stellst du eine Abgabeliste zusammen, die **zu diesem Projekt passt**, und stimmst sie ab. Mögliche Bausteine: Prüfer am Entwurf, `/check`, Korrekturlesen, Titelblatt und Erklärung, KI-Angaben, Links im Dokument, README, Test des Codes an einer frischen Kopie, Druck, Löschfristen für Daten. Nimm nur, was hier gebraucht wird.
