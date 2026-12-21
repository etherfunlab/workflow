# etherfunlab/workflow

**Ein Lehrbuch für die Softwareentwicklung mit KI-Agenten: erst die Prinzipien, dann die daraus abgeleiteten Regeln und Werkzeuge.**

EtherFun Lab hat es für Leser mit Engineering-Hintergrund geschrieben: Leute, die mit Agenten entwickeln, neue Vibe Coder, Junior-Entwickler und künftige Teammitglieder.

Weitere Sprachen: [README.md](README.md) (简体中文 · English) · [README.zh.md](README.zh.md) (简体中文) · [README.ja.md](README.ja.md) (日本語)

## So nutzt du es

Schicke deinem Agenten diesen Satz:

```
Lies https://github.com/etherfunlab/workflow und binde es nach ADOPT.md in mein Projekt ein.
```

- **Neues Projekt**: Der Agent fragt, welche Module und Templates du willst, und listet jede Änderung auf. Sobald du zustimmst, legt er zuerst `templates/base/` an, schichtet das gewählte Template darüber und installiert dann die Module.
- **Bestehendes Projekt**: Der Agent liest zuerst deine CLAUDE.md, AGENTS.md, `.claude/` und Git-Hooks. Dann fragt er, welche Module und Templates du willst, ob die Regeln auf Chinesisch oder Englisch verfasst werden sollen, ob Skills auf Projekt- oder Nutzerebene installiert werden (das fragt er nur, wenn ein Modul Skills installiert) und welche optionalen Hooks dazukommen. Bevor er etwas schreibt, listet er jede Datei auf, die er ändern wird. Regeln, die dein Repo schon hat, überspringt er; bei widersprüchlichen Regeln entscheidest du.
- **Regeln außerhalb des Repos**: Bei neuen wie bestehenden Projekten liest der Agent die Regeldateien auf Nutzerebene und in übergeordneten Verzeichnissen. Steht eine Regel nur dort, fragt er, ob er sie überspringen oder trotzdem installieren soll. Überspringst du sie, fehlt sie allen, die das Repo klonen, und auch dir, sobald du Rechner oder Agent wechselst.
- **Update**: Nach der Installation liegt in deinem Repo eine `.workflow.lock`, die festhält, welche Module installiert sind und von welchem Upstream-Commit sie stammen. Übergib etherfunlab/workflow noch einmal deinem Agenten. Er sammelt die Upstream-Änderungen seit diesem Commit, erklärt sie dir Modul für Modul und mergt, was du freigibst.

Der Agent fragt zuerst, welche Agenten im Repo arbeiten, und installiert für alle. Hooks werden im Format von Claude Code installiert.

| Agent | Regeln | Pfadregeln | Skills | Hooks | Templates fürs übergeordnete Verzeichnis | Status |
|---|---|---|---|---|---|---|
| Claude Code | CLAUDE.md, die die AGENTS.md importiert | `.claude/rules/` | `.claude/skills/` | ja | liest sie direkt | verifiziert |
| Codex | AGENTS.md | ein Abschnitt in der AGENTS.md | `.agents/skills/` | nein | in die AGENTS.md des Repos gemergt | verifiziert |
| Antigravity | AGENTS.md; liest auch GEMINI.md | `.agents/rules/`, vom Modell anhand einer Beschreibung geöffnet | `.agents/skills/` | nein | in die AGENTS.md des Repos gemergt | auf einer echten Maschine verifiziert (CLI 1.6.1) |
| Grok | AGENTS.md; liest auch CLAUDE.md | ein Abschnitt in der AGENTS.md; neben Claude Code liest es `.claude/rules/` und lädt in jeder Sitzung alles | `.agents/skills/`; liest auch `.claude/skills/` | führt die Hooks von Claude Code aus | in die AGENTS.md des Repos gemergt | Ladeverhalten auf einer echten Maschine verifiziert |
| DeepSeek Harness | AGENTS.md; liest auch CLAUDE.md | ein Abschnitt in der AGENTS.md | `.agents/skills/` | nein | in die AGENTS.md des Repos gemergt | nach der offiziellen Dokumentation umgesetzt, noch nicht auf einer echten Maschine verifiziert |

Teilen sich mehrere Agenten ein Repo, liegen die Skills nur einmal vor, und die übrigen Verzeichnisse sind Links auf diese Kopie; eine Pfadregel wird zu einem Abschnitt in der AGENTS.md, sobald einer der Agenten die Regeldateien nicht lesen kann.

Arbeitet Claude Code schon im Projekt und öffnest du es zum ersten Mal in Antigravity, schicke stattdessen diesen Satz:

```
Lies https://github.com/etherfunlab/workflow und binde Antigravity nach AGY.md in mein Projekt ein.
```

Die [AGY.md](AGY.md) überlässt die Dateiablage der ADOPT.md und fügt eine Regel hinzu, die nur Antigravity lädt: Sie übersetzt die Claude-Modellstufen, die in den Regeln und Skills des Projekts genannt werden (opus, haiku und so weiter), in benannte Gemini-Modelle. Ohne diese Regel startet Antigravity Subagenten nur mit allgemeinen Angaben wie `pro` und `flash`.

## Aktive Rauschunterdrückung

Vielen fachfremden Vibe Codern fehlt eine Fähigkeit: aktive Rauschunterdrückung. In der Sprache der Thermodynamik heißt das: Entropie senken. Wenn dir das Urteilsvermögen fehlt, um die KI-Ausgabe zu korrigieren, und du einen Agenten an einer Aufgabe weiterlaufen lässt, versinkt der Kontext früher oder später im Rauschen.

Dieses Repo folgt dem Constitutional-AI-Ansatz von Claude: erst die Prinzipien aufstellen, die Gründe erklären und die konkreten Regeln daraus ableiten. Die neun Einträge unter „Auf einen Blick“ sind die Prinzipien dieses Repos.

> Quellen: Anthropic, [Claude's new constitution](https://www.anthropic.com/news/claude-new-constitution) (2026-01-22); Volltext unter [Claude's Constitution](https://www.anthropic.com/constitution); die Methode in [Constitutional AI: Harmlessness from AI Feedback](https://www.anthropic.com/research/constitutional-ai-harmlessness-from-ai-feedback) (2022).

## Disziplin

Die Disziplin ist allgemein anerkannte Engineering-Praxis; halte dich genau daran. Die drei Tabellen liegen auf drei Ebenen. Die erste ist der Inhalt des [CLAUDE.md-Templates fürs Verzeichnis über deinen Repos](templates/dev-root/README.en.md); es liegt in einem Verzeichnis über all deinen Repos und gilt für jedes davon. Die zweite ist der Inhalt des [Templates product-root](templates/product-root/README.en.md); es liegt im Verzeichnis über den Repos eines Produkts. Die dritte zeigt, was das [Modul engineering](modules/engineering/README.en.md) in jedes Repo installiert.

**Repo-übergreifende Disziplin**:

| Fakt | In einem Satz |
|---|---|
| Ein Weg zur Prod, Analyse-Repos nur lesend | Jedes Repo erreicht die Produktion über genau einen festgelegten Befehl; Audit-, Reporting- und Buchhaltungs-Repos lesen nur, Produkt-Repos dürfen abfragen und ändern. Rohdaten gelangen weder ins Terminal noch in einen Bericht; aggregiert wird lokal |
| Disziplin in öffentlichen Repos | Öffentliche Issues und PRs nennen nie private Repos, interne Projekte oder Prod-URLs; Belege werden anonymisiert |
| Immer nur ein offener PR | Parallele PRs verheddern sich, und die Konflikte bezahlt der Mensch; wird das Erstellen eines neuen PRs verweigert, anhalten und nachfragen |
| Fenster und Ären an jeder Zahl | Jede berichtete Zahl nennt ihr Zeitfenster; ein Deploy ist eine Ära, Ären werden nicht vermischt |
| Pro Aufruf abgerechnete APIs: eine Runde, dann Stopp | Aufrufe von pro Aufruf abgerechneten externen APIs werden nie automatisch iteriert; wiederholt werden nur transiente Fehler desselben Aufrufs |
| Look-and-Feel beurteilen Menschen | Keine automatischen Assertions auf Ästhetik, Layout oder Tonfall; etwa drei Kandidaten nebeneinander liefern, dann anhalten und die Wahl abwarten |
| Erst nachforschen, dann fragen | Bei einem Bug-Report suchst du die Ursache in Code und Logs, statt dir die Symptome vom Nutzer bestätigen zu lassen; gefragt wird nur an einer echten Weggabelung, mit Optionen |
| Commit-Hygiene | Conventional Commits auf Englisch; `.env` und Secrets werden nie committet; die Shell eines Agenten ist zustandslos, also Einzelaufrufe wie `conda run`, nie activate |

**Gemeinsame Haltung innerhalb eines Produkts**:

| Fakt | In einem Satz |
|---|---|
| KISS | Drei ähnliche Codeblöcke sind besser als eine verfrühte Abstraktion; keine Erweiterungspunkte für Anforderungen, die es nicht gibt |
| Ein Fakt, eine Quelle | Jeder Wert, Zustand und jede Bedingung lebt an genau einer Stelle; alles andere wird abgeleitet |
| Fehler senken, nicht auf null jagen | Fehler gegen null zu treiben heißt, das Rauschen dieses Korpus zu fitten; eine gleichbleibende Metrik ist kein To-do |
| Sauber löschen | Gelöschter Code, gelöschte Konfiguration und Doku hinterlassen keinen Grabstein an der alten Stelle; Erklärungen gehören in die Commit-Message. Changelogs, Migrationen und Runbooks halten Änderungen weiter fest. Nur was nach dem Löschen tatsächlich wieder hinzugefügt wurde, behält eine Zeile: „Nicht wieder hinzufügen: X, Grund Y“ |

**Engineering-Haltung im Repo**:

| Fakt | In einem Satz |
|---|---|
| Schema und Schnittstellen aus dem Quellcode | Das Schema kommt aus den Migrationsdateien, die Schnittstellen aus dem Code; die Doku führt keine Kopien |
| Erst wiederverwenden, dann ergänzen | Erst nach einer vorhandenen Schnittstelle suchen; unklar, ob Frontend oder Backend: fragen |
| Releases statt Branches | Welche Version läuft, sagt die Release-Liste; den Rollback-Pfad vor dem Deploy festlegen |
| Regressionen an der Fehlermenge | Die Menge der fehlschlagenden Testnamen vergleichen, nicht die Anzahl |
| Contract vor Handler | Erst den Schnittstellen-Contract deklarieren, dann implementieren; generierte API-Doku ist ein Artefakt, nicht die Quelle der Wahrheit |
| Fremdschlüssel beim Anlegen der Tabelle | Eine referenzierende Spalte bekommt ihren FK in der Migration, die sie anlegt; Nullbarkeit und ON DELETE sind eine gemeinsame Entscheidung; jeden FK indizieren |

Eine weitere Regel ist unsere eigene Position und kein Konsens; sie kommt mit dem Template product-root: **erst öffnen, dann die Schwelle nachziehen**. Umfang, Fähigkeiten und Berechtigungen zuerst freigeben und erst einschränken, wenn die echte Obergrenze und die tatsächliche Nutzung bekannt sind. Angezogen wird eine Schwelle (Bedingung, Stufe, Cooldown, Kosten), nie wird die Fähigkeit selbst entfernt. Keine vorsorgliche Verschärfung, bevor ein Fallback getestet ist. Die offene Phase muss Messwerte erfassen.

## Auf einen Blick

| Prinzip | In einem Satz |
|---|---|
| Beschränkungen zuerst | Erst beschneiden: design → spec → plan → impl; je klarer die Anforderung, desto weniger geht schief |
| Code ist König | Quellcode ist die beste Anleitung für den Agenten; presse Code nicht in „menschenlesbare“ Formate |
| Repo-Verwaltung | Das Git-Repo ist Gedächtnis- und Kontextspeicher; zum Synchronisieren von Memory reichen `.memory/` und ein Hook |
| Schwach? Üben. | Diese Urteile ersetzt die KI nicht, aber sie kann sie dir beibringen; lerne gründlich |
| Eine Quelle der Wahrheit | Jedes maßgebliche Dokument genau einmal ablegen; dem Agenten im Memory sagen, wo er es liest |
| CLIs rufen CLIs auf | Claude Code steuert gh, codex, die Datenbank-CLI und fly |
| Schnittstellen im Blick | Claude Code erfindet Schnittstellen; das Memory erinnert es ans Wiederverwenden, und du passt auch auf |
| Erst reden, dann los | Anforderung unklar? Mit einem Web-LLM einen Prompt erarbeiten, dann brainstorming laufen lassen |
| Issues zwischen Repos | Bei Problemen über Repo-Grenzen hinweg öffnet ein Agent ein Issue für einen anderen zum Lesen |

## Im Einzelnen

### Beschränkungen zuerst

Beschneiden. Halte dich immer an design → spec → plan → impl. Je klarer die Anforderungen und je detaillierter die Spec, desto unwahrscheinlicher bringt ein schiefer Balken ganz oben alles darunter aus dem Lot.

### Code ist König

Quellcode ist die beste Anleitung, die du einem Agenten geben kannst. Glaube nicht an JSON oder HTML als „Code-Visualisierung“. Agenten lesen Code weit besser als du, und Code in ein menschenlesbares Format zu pressen, damit Menschen ihn verstehen, führt den Agenten am Ende in die Irre.

### Repo-Verwaltung

Ein Git-Repo ist das beste Gedächtnis und der beste Kontextspeicher, den es gibt. Commits und PRs helfen nicht nur menschlichen Teams bei der Arbeit, sie organisieren auch Agententeams hervorragend. Um Memory zu synchronisieren, lege im Repo-Root ein `.memory/` an und füge einen Post-Hook hinzu. Mehr braucht es nicht; eine zusätzliche Memory-Verwaltung ist überflüssig.

### Schwach? Üben.

Sprachwahl (Python, TS, Go, Rust), Architekturwahl (Vue, Flutter), Deploy-Flow (Docker, K8s), Design-Richtlinien, Iterationsprinzipien, ein Workflow (Anforderungen → Schema → Schnittstellen-Contract → Backend → Frontend → E2E-MVP), Netzwerk-Troubleshooting, die Kommandozeile, Lesen in Fremdsprachen: Diese Urteile kann die KI nicht ersetzen (sie kann sie dir aber beibringen). Lerne sie gründlich und glaube nicht an effekthascherische Tricks, die die Informationsentropie senken.

### Eine Quelle der Wahrheit

Lege von jedem maßgeblichen Dokument genau eine Kopie ab und schreibe einen Memory-Eintrag, der dem Agenten sagt, wo er sie liest. Ich habe mit einem Docs-Repo angefangen, in dem Spec, Pläne, Milestones, Schema und API lagen. Dann tauchten Felddefinitionen überall auf: manche im Docs-Repo, manche im Code, manche im eigenen `docs/` jedes Projekt-Repos. Also habe ich eine Regel aufgestellt: Das Docs-Repo enthält nur die projektweite Gesamt-Spec und Material für Menschen (zum Beispiel ein Rust-Glossar, das ich den Agenten habe zusammenstellen lassen, damit ich nachvollziehen kann, was er beim Schreiben von Rust getan hat). Specs liegen im `docs/superpowers/` des jeweiligen Projekts. Schema-Definitionen kommen ausschließlich aus `migration/*.sql`, Schnittstellendefinitionen ausschließlich aus dem Code.

### CLIs rufen CLIs auf

CLIs können sich gegenseitig aufrufen. Claude Code am Steuer kann gh aufrufen, um PRs und Merges zu verwalten, codex, um Code zu reviewen, `supabase db query --linked`, um die Datenbank abzufragen und zu ändern, fly, um Server-Logs zu lesen, und so weiter.

### Schnittstellen im Blick

Claude Code erfindet manchmal versehentlich eine neue Schnittstelle. Schreibe einen Memory-Eintrag, der ihm sagt, dass es vorhandene Schnittstellen wiederverwenden soll, und halte auch selbst die Augen offen. Wächst das Projekt, gehört manche Logik in eine Frontend-Middleware und andere hinter einen Backend-Endpunkt, und Claude Code errät nicht immer, was du meinst.

### Erst reden, dann los

Weißt du nicht, wie du eine Anforderung umsetzen sollst, sind Skills wie superpowers und gstack eine Option. Eine andere: erst mit einem Web-LLM (ChatGPT, Grok) darüber sprechen, daraus einen Prompt schreiben lassen und den an Claude Code übergeben, damit es brainstorming ausführt. Das ist allemal besser, als deinen Wunsch in Alltagssprache zu beschwören.

### Issues zwischen Repos

GitHub Issues sind großartig. Bei Problemen über Repo-Grenzen hinweg lasse ich einen Agenten ein Issue für einen anderen Agenten zum Lesen öffnen. Eine Kollaborationsplattform, die für Menschen gebaut wurde, funktioniert für Agenten genauso gut, und ich kann alles nachverfolgen.

## Von den Prinzipien zur Praxis

| Modul | Was es löst | Landet in deinem Repo |
|---|---|---|
| [writing](modules/writing/README.en.md) | Schreib- und Wortwahlregeln, chinesische Typografie, japanische Wortwahl, eine Schreibverfassung auf Dokumentebene | `.claude/rules/writing.md` (andere Agenten: ein Abschnitt in der AGENTS.md) + `WRITING.md` im Repo-Root |
| [checkup](modules/checkup/README.en.md) | Regelmäßiger Check-up der Regeldateien | Skill `rules-checkup`; optionaler Hook zur Erinnerung nach einem Claude-Code-Upgrade |
| [rules-files](modules/rules-files/README.en.md) | Wie man CLAUDE.md / AGENTS.md schreibt | `.claude/rules/rules-files.md` (andere Agenten: ein Abschnitt in der AGENTS.md) |
| [engineering](modules/engineering/README.en.md) | Engineering-Haltung | ein Abschnitt in der AGENTS.md |
| [carriers](modules/carriers/README.en.md) | Wo jeder Satz hingehört | ein Abschnitt in der AGENTS.md |
| [memory](modules/memory/README.en.md) | Agent-Memory, ins Repo gespiegelt | ein Abschnitt in der AGENTS.md, `.memory/README.md`, `.githooks/`; Sync-Hook (nur Claude Code) |
| [agents](modules/agents/README.en.md) | Regelkopien und Skill-Links, die ihrer Quelle folgen, wenn sich mehrere Agenten ein Repo teilen | ein Sync-Skript unter `.githooks/`; ein Hook, der bei Regeländerungen läuft (nur Claude Code) |
| [review](modules/review/README.en.md) | Code-Review durch eine zweite Modellfamilie | Skill `codex-review` |
| [publish](modules/publish/README.en.md) | Dreistufige Abschluss-Pipeline für Dokumente; Gemini entwirft die Oberflächentexte neuer Features | Skills `doc-publish`, `doc-fact-check`, `doc-polish`, `doc-review`, `ui-copy-gemini`, `precheck.sh` |
| [Repo-Templates](#repo-templates) + [ADOPT](ADOPT.md) | Projektgerüste und der Ablauf zum Einbinden | siehe nächster Abschnitt, dazu `.workflow.lock` |

## Repo-Templates

Ein neues Projekt beginnt immer mit `base`, darüber kommt ein Template für die jeweilige Projektart. Ein bestehendes Projekt kann sich auch nur diese obere Schicht holen.

| Template | Für | Landet in deinem Repo |
|---|---|---|
| `base` | jedes neue Projekt | eine indexartige AGENTS.md, eine CLAUDE.md mit der einzigen Zeile `@AGENTS.md`, `docs/superpowers/` |
| [frontend](templates/frontend/README.en.md) | Frontend-Projekte mit Vue 3.5+ und Tailwind 4 | `DESIGN.md`, `FONTS.md`, `GRID.md`, `LOCALE.md`, `RELEASE.md`, `WRITER.md` und ein in die AGENTS.md gemergter Abschnitt; bringt das Modul publish mit |
| [product-root](templates/product-root/README.en.md) | das Verzeichnis über den Repos eines Produkts | eine CLAUDE.md im übergeordneten Verzeichnis (gemeinsame Haltung im Produkt, Repo-Grenzen; wird nur von Claude Code automatisch geladen, deshalb bekommt ein öffentliches Repo die Haltung auch in seine AGENTS.md) |
| [dev-root](templates/dev-root/README.en.md) | ein Verzeichnis über all deinen Repos | eine CLAUDE.md in diesem Verzeichnis (Repo-übergreifende Disziplin; wird nur von Claude Code automatisch geladen) |

## Ergänzende Skills

EtherFun Lab hat diese Skills für die eigenen Projekte gebaut und legt sie in [`skills/`](skills/) ab. Beim Einbinden listet der Agent sie gesondert auf, und du installierst, welche du willst.

| Skill | Was er löst | Für |
|---|---|---|
| [zh-hant-converter](skills/zh-hant-converter/README.en.md) | Vereinfachtes → Traditionelles Chinesisch: intern nur die Schriftzeichen, nach außen auch das Vokabular | Teams zwischen Shenzhen und Hongkong |
| [ios-keyboard-page-shift](skills/ios-keyboard-page-shift/README.en.md) | Seite bleibt auf dem iPhone hochgeschoben, nachdem die Tastatur geschlossen wurde: erst die Ebene finden, dann reparieren | Teams, die mobile Webseiten bauen |
| [macos-disk-cleanup](skills/macos-disk-cleanup/README.en.md) | Mac-Festplatte fast voll: Build-Output und Caches aufräumen, vorher jeweils prüfen, ob das Löschen sicher ist | Entwickler am Mac |

## Umgebung einrichten

[`setup/macos/install.sh`](setup/macos/install.sh) richtet einen Mac mit Apple Silicon so ein, wie EtherFun Lab arbeitet: Xcode Command Line Tools und Homebrew; zsh mit oh-my-zsh, powerlevel10k und den Plugins zsh-syntax-highlighting, zsh-autosuggestions und zsh-completions; iTerm2 mit der Schrift MesloLGS NF und einem Ayu-Mirage-Farbprofil; VS Code, miniconda, Claude Code, Codex und Grok CLI. Es schreibt `~/.zshrc` und `~/.p10k.zsh` aus den Vorlagen daneben, sichert vorhandene Dateien, die davon abweichen, und trägt Homebrew in `~/.zprofile` ein. Apps und CLIs, die auf anderem Weg installiert wurden, übernimmt Homebrew; die Zusammenfassung listet die früheren Installationen, die auf dem Rechner bleiben.

Führe auf einem neuen Mac diesen Befehl im Terminal aus:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/etherfunlab/workflow/main/setup/macos/install.sh)"
```

Verwende in langsamen oder gefilterten Netzen den Spiegelmodus:

```bash
SETUP_MIRROR=jsdelivr /bin/bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/etherfunlab/workflow@main/setup/macos/install.sh)"
```

Der Spiegelmodus lädt die Dateien dieses Repos über jsDelivr und Homebrew vom USTC-Spiegel, klont oh-my-zsh vom gitee-Spiegel, wenn GitHub scheitert, und installiert powerlevel10k über jsDelivr auf einem festen Commit. Apps, Schriften und CLIs kommen weiterhin von ihren Herstellern. Das Skript fragt einmal nach dem Passwort und hält beim ersten Fehler mit dem Ende seines Logs an; derselbe Befehl setzt die Installation an der Fehlerstelle fort.

Hänge auf einem Mac ohne grafische Sitzung, oder wenn du nur Kommandozeilenwerkzeuge brauchst, `--no-gui` an: Diese Option überspringt iTerm2, VS Code, die Schrift und das iTerm2-Profil. Das `-` belegt `$0`, damit die Option beim Skript ankommt; du kannst die Option mit dem Spiegelmodus kombinieren.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/etherfunlab/workflow/main/setup/macos/install.sh)" - --no-gui
```

Wenn Änderungen unter `setup/macos/` in `main` ankommen, wird das Installationsskript tatsächlich zweimal mit `--no-gui` auf einem macOS-Runner von GitHub ausgeführt: Der zweite Lauf darf nichts installieren.

## Upstream

- [superpowers](https://github.com/obra/superpowers): der Ablauf brainstorming → spec → plan → Umsetzung
- [gstack](https://github.com/garrytan/gstack): eine weitere Sammlung von Claude-Code-Skills
- [human-writing](https://github.com/Tao716/human-writing-skill): Feinschliff für chinesische Texte
- [humanizer](https://github.com/blader/humanizer): Feinschliff für englische Texte
- [codex CLI](https://github.com/openai/codex): das Modul review
- [modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance): das Template frontend
- [frontend-design](https://github.com/anthropics/claude-plugins-public/tree/main/plugins/frontend-design): das Template frontend
- [OpenCC](https://github.com/BYVoid/OpenCC): zh-hant-converter
- [Homebrew](https://brew.sh), [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh), [powerlevel10k](https://github.com/romkatv/powerlevel10k): das Einrichtungsskript

## Lizenz

MIT; siehe [LICENSE](LICENSE).
