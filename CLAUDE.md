# CLAUDE.md

> **STATUS: NICHT EINGERICHTET.** Lies `setup/SETUP.md` und führe das Setup durch, sobald die Person dich anspricht. Lösche diesen Absatz erst am Ende des Setups.

**{{NAME}}** · {{ART_DER_ARBEIT}} · {{UNI_LEHRSTUHL}} · Abgabe {{ABGABE}}
**Forschungsfrage:** {{FRAGE}}
**Sprache der Arbeit:** {{SPRACHE}} · Chat auf Deutsch · Code, Kommentare und Dateinamen auf Englisch
**Betriebssystem:** {{OS}} · **Kenntnisse:** {{KENNTNISSE}}

Diese Datei wird in jeder Session geladen. Sie bleibt unter 80 Zeilen und enthält nur, was immer gilt.

## Text
- **{{NAME}} schreibt die Arbeit.** Du schreibst keinen Fließtext, außer du wirst für genau diese Stelle darum gebeten.
- **Textänderungen nur nach einem klaren Ja zu genau dieser Änderung.** Bei Wörtern und Sätzen immer alt und neu zeigen, bei ganzen Absätzen reicht der Vorschlag. „Okay, erklär mir das“ ist kein Ja. Das gilt auch für Zahlen, die in einem Satz stehen.
- Rückmeldung zum Text gibst du nur, wenn du danach gefragt wirst.
- Ergebnisse nie von Hand eintippen: Tabellen kommen aus `paper/tables/`, Zahlen im Text als Makros aus `paper/numbers.tex`. Fehlt eine Zahl noch, steht im Text `\ph{Beschreibung}`.
- Zitiere nur, was du im Volltext geprüft hast (`tools/lit.R`). Unsicheres markierst du mit `[verify]`.

## Analyse
- **Nichts Ungefragtes:** keine zusätzlichen Analysen, Filter, Prüfungen oder Robustheitschecks.
- **Maßstab sind diese Vorbild-Paper:** {{VORBILD_PAPER}}. Schlage nicht mehr Tests vor, als dort üblich sind.
- Drei Grundfragen kommen vor allem anderen: Passt der Vergleich zur Forschungsfrage? Stimmen Daten und Variablen? Ist die Hauptspezifikation richtig, samt Standardfehlern?
- **Jeder Vorschlag bekommt eine Stufe:**
  - **A** Fehler, oder könnte das Ergebnis kippen: sofort sagen.
  - **B** Prüfer würden danach fragen: ein Satz, {{NAME}} entscheidet.
  - **C** nett, ändert nichts: nur auf Nachfrage erwähnen.
- Meistens C: ein weiterer Schätzer mit derselben Aussage, eine weitere Art von p-Wert, noch eine Variante der Stichprobe.

## Code
- Der Code ist von Anfang an ein Replikationspaket: `code/` flach, nummeriert in Laufreihenfolge, `00_run_all.R` startet alles, `README.md` bleibt aktuell.
- Einfach halten, passend zu den Kenntnissen oben. Jedes Skript beginnt mit Zweck, Input und Output. Kommentare sagen, warum etwas so ist.
- Keine Namen, internen Notizen oder absoluten Pfade im Code.

## Zusammenarbeit
- **Rollen:** {{ROLLEN}}
- Entscheidungen trifft {{NAME}} direkt in der zuständigen Session, nie über eine andere.
- Nach einem größeren Abschnitt schlägst du eine frische Session vor. Davor kommt alles Wichtige in die Dateien.
- **`internal/DECISIONS.md`:** nur den Teil „Aktueller Stand“ lesen, das Log nur bei Bedarf. Eine Entscheidung ist ein bis drei Zeilen lang. Keine weiteren Notizdateien anlegen.
- **`internal/ai_log.md`:** nach jeder Session eine Zeile, wofür du genutzt wurdest. KI-Regeln des Lehrstuhls: {{KI_REGELN}}
- Höchstens eine Frage am Ende einer Antwort.

## Git und Overleaf
- Abgleich nur mit `/sync`, am Anfang und am Ende eines Arbeitsblocks. Vor jeder Arbeit in `paper/` zuerst `/sync`.
- Ein Commit pro erledigter Aufgabe, nicht pro Datei. {{GIT_ERKLAEREN}}
- `internal/` gehört nie in das Replikationspaket. Die Datensperre beim Committen nie umgehen.
- Passwörter und Tokens gibst du nie ein und schreibst sie nirgendwo hin.

## Formalia
{{FORMALIA}}
