#!/usr/bin/env python3
"""Create a standalone defense packet PDF from verified offline project artifacts."""
from pathlib import Path
from xml.sax.saxutils import escape
import sqlite3
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.enums import TA_LEFT, TA_CENTER
from reportlab.lib.units import mm
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, Image, PageBreak, KeepTogether, HRFlowable

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / 'docs' / 'offline'
DEST = DOCS / 'PROFESSOR_PROJECT_REPORT.pdf'
W, H = A4
NAVY = colors.HexColor('#15172b')
TEAL = colors.HexColor('#197d7e')
GOLD = colors.HexColor('#c68c31')
PAPER = colors.HexColor('#f4f6f8')
GRAY = colors.HexColor('#576174')
styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name='TitleCustom',fontName='Helvetica-Bold',fontSize=31,leading=38,textColor=NAVY,spaceAfter=16))
styles.add(ParagraphStyle(name='SubCustom',fontSize=14,leading=22,textColor=TEAL,spaceAfter=20))
styles.add(ParagraphStyle(name='H1Custom',fontName='Helvetica-Bold',fontSize=16,leading=22,textColor=NAVY,spaceBefore=15,spaceAfter=9,keepWithNext=True))
styles.add(ParagraphStyle(name='H2Custom',fontName='Helvetica-Bold',fontSize=11,leading=16,textColor=TEAL,spaceBefore=12,spaceAfter=5,keepWithNext=True))
styles.add(ParagraphStyle(name='Pcustom',fontSize=9.2,leading=14.4,textColor=NAVY,spaceAfter=8))
styles.add(ParagraphStyle(name='SmCustom',fontSize=7.9,leading=11.6,textColor=NAVY,spaceAfter=5))
styles.add(ParagraphStyle(name='TinyCustom',fontSize=6.9,leading=10,textColor=NAVY,spaceAfter=0))
styles.add(ParagraphStyle(name='Bcustom',fontSize=9.2,leading=14.5,leftIndent=15,firstLineIndent=-9,spaceAfter=7,textColor=NAVY))
styles.add(ParagraphStyle(name='CallCustom',fontName='Helvetica-Bold',fontSize=9,leading=13,textColor=TEAL,spaceAfter=8))
S=[]
def p(text, style='Pcustom'): S.append(Paragraph(text,styles[style]))
def b(text): p('&#8226; '+text,'Bcustom')
def h1(text): p(text,'H1Custom')
def h2(text): p(text,'H2Custom')
def gap(n=6): S.append(Spacer(1,n*mm))
def pg(): S.append(PageBreak())
def rows_table(rows,widths, header=True, tiny=False):
  cell_style = styles['TinyCustom' if tiny else 'SmCustom']
  formatted = [[Paragraph(escape(str(v)).replace('\n','<br/>'),cell_style) for v in row] for row in rows]
  table=Table(formatted,colWidths=widths,repeatRows=1 if header else 0,hAlign='LEFT')
  commands=[('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),7),('RIGHTPADDING',(0,0),(-1,-1),7),('TOPPADDING',(0,0),(-1,-1),6),('BOTTOMPADDING',(0,0),(-1,-1),6),('LINEBELOW',(0,0),(-1,-1),.2,colors.HexColor('#dce2ea')),('ROWBACKGROUNDS',(0,1 if header else 0),(-1,-1),[colors.white,PAPER])]
  if header: commands += [('BACKGROUND',(0,0),(-1,0),NAVY),('TEXTCOLOR',(0,0),(-1,0),colors.white)]
  table.setStyle(TableStyle(commands))
  # Table style TEXTCOLOR cannot recolor Paragraph, so header has their own white text if desired.
  S.append(table);gap(2)

def footer(canvas,doc):
  canvas.saveState()
  canvas.setFillColor(NAVY);canvas.rect(0,H-18*mm,W,18*mm,stroke=0,fill=1)
  canvas.setFont('Helvetica-Bold',9);canvas.setFillColor(colors.white)
  canvas.drawString(19*mm,H-11.5*mm,'QUERY, KABAYAN!  /  OFFLINE PROJECT REPORT')
  canvas.setStrokeColor(colors.HexColor('#dfe4eb'));canvas.line(19*mm,16*mm,W-19*mm,16*mm)
  canvas.setFont('Helvetica',8);canvas.setFillColor(GRAY)
  canvas.drawString(19*mm,10*mm,'DAVSU  |  Android + Windows  |  20 SQL missions  |  Nov 20, 2026')
  canvas.drawRightString(W-19*mm,10*mm,'Page %s'%doc.page)
  canvas.restoreState()

doc=SimpleDocTemplate(str(DEST),pagesize=A4,topMargin=29*mm,bottomMargin=22*mm,leftMargin=19*mm,rightMargin=19*mm,title='Query, Kabayan! - Professor Project Report',author='Query, Kabayan! Project Team')
usable=W-38*mm

# Cover
S.append(Spacer(1,32*mm))
p('QUERY, KABAYAN!', 'TitleCustom')
p('Standalone Offline SQL Educational Adventure', 'SubCustom')
S.append(HRFlowable(width='100%',thickness=2,color=GOLD));gap(8)
p('<b>Academic project report and technical defense reference</b>','H1Custom')
p('Target deliverables: an independently installable Android APK and an extract-and-run Windows desktop application. Each contains real SQL practice, mission grading, story content, visual assets, and persistent local saves.')
rows_table([['Setting','Filipino college campus: DAVSU'],['Main characters','Gabo and Jodi'],['Learning experience','20 structured SQL missions across five chapters'],['Game technology','Flutter + Dart + embedded SQLite'],['Deployment model','Local-only; no MySQL, Node.js, web server or internet needed by players'],['Project state','Offline SQLite course queries verified; native APK/Windows builds are pending']], [110,usable-110],header=False)
gap(16)
p('<b>Academic integrity note:</b> this document distinguishes implementation evidence from tests that remain outstanding. All 20 supplied SQL solutions have been executed and compared with expected results in Python SQLite. The Flutter native applications have not been compiled or executed in the available environment.', 'CallCustom')
pg()

h1('1. Project purpose and learning outcomes')
p('Query, Kabayan! combines character-led storytelling with actual relational database queries. Students navigate a campus investigation, read short SQL lessons, write SELECT queries against fictional DAVSU records, inspect results, and earn mission scores. The application is meant to demonstrate database modeling, SQL use, interactive learning design and software engineering in one deliverable.')
h2('User-facing features retained from the existing game')
for s in ['Character selection between Gabo and Jodi, including portrait expression states and story dialogue.','20 mission sequence with lessons, SQL editor, two hints, five attempts per mission, feedback, scoring and progression.','Schema viewer with table names, fields, key indicators and foreign key references.','Campus-themed pixel-art backgrounds, game illustrations, sound effects and narrative clue/evidence screens.','Saved game state stored on the device and restored after restarting the app.']: b(s)
h2('What changed compared with the earlier project')
rows_table([['Earlier version','Standalone conversion'],['Flutter web/Express REST API/MySQL','Flutter Android and Windows native clients, embedded Dart local service, SQLite'],['Backend HTTP grading request','In-process Dart grading and a read-only SQLite query worker'],['MySQL course and practice schemas','Bundled SQLite content and practice databases'],['Server-based player saves','SQLite save database per device']], [usable*.47,usable*.53])

h1('2. Technology selection')
rows_table([['Component','Role / design reason'],['Flutter','One UI and asset codebase for Android and Windows, with native build targets.'],['Dart','Game state, data transfer models, SQL restrictions, grading and workflow logic.'],['SQLite / sqlite3 package','Real SQL engine embedded in the app; no separate database installation.'],['path_provider','Provides platform-specific local application support folder for database files.'],['Dart Isolate','Runs potentially slow SELECT operations away from the Flutter UI isolate.'],['Graphviz','Generates readable ERD and architecture diagrams from reproducible source.'],['GitHub Actions','Configured to run analysis/tests and attempt platform builds after a repository push.']], [115,usable-115])

h1('3. Application architecture')
p('The final design is a three-layer local architecture: presentation (Flutter screens), application services (Dart API-compatible adapter and validator) and storage (three SQLite databases). All game features are invoked inside the application process. External networking is not part of this runtime.')
img=Image(str(DOCS/'ARCHITECTURE_DIAGRAM.png'))
scale=min(usable/img.imageWidth,125*mm/img.imageHeight)
img.drawWidth=img.imageWidth*scale;img.drawHeight=img.imageHeight*scale
S.append(img);gap(2)
p('Figure 1. Proposed and implemented local runtime path. The code contains a previous Express/MySQL implementation for historical reference only.','SmCustom')

h2('Database responsibilities')
for s in ['content.sqlite (read only): chapters, lessons, challenges, expected query results and worked solutions.','practice.sqlite (read only for learners): eight fictional school-data tables that are queried during missions.','progress.sqlite (read/write): local player identity, chapter status, per-mission progress, hint count, attempts and earned score.']: b(s)
p('The databases are separate on purpose: user SQL is evaluated against practice data without providing a connection to local saves or the answer keys. Relationships between these file boundaries are logical application relationships, not direct SQLite foreign keys.')

h1('4. Query execution and grading pipeline')
for s in ['Player opens Mission n. Flutter calls the offline ApiService.getChallenge, which loads briefing, lesson, starter SQL, current status and already unlocked hints.','The student submits SQL. validateLearnerSql permits one SELECT statement and rejects comments, mutation keywords, control statements, oversized input and several expensive constructs.','The application starts a separate Dart isolate. The isolate opens practice.sqlite in SQLite read-only mode with PRAGMA query_only and executes a limited, nested SELECT.','The parent receives columns/rows or a SQLite error. A three-second timeout kills the isolate if the query does not return.','The grading engine compares projected column names, row counts and normalized duplicate-preserving row multisets. For ORDER BY-sensitive missions it also checks returned order.','A SQLite transaction logs the attempt, updates completion and score, and recalculates chapter progress. The UI shows feedback and, after five unsuccessful attempts, the worked solution.']: b(s)
h2('Scoring calculation')
p('Successful answer: <b>max(0, mission maximum - 10 points per previous failed attempt - 15 points per hint)</b>. A correct first attempt with no hints earns full points. After the fifth failed attempt, the worked solution is revealed and the mission is completed with 10 points (capped at the mission maximum). Rejected SQL does not consume an attempt.')
h2('Threat model')
p('There is no public HTTP API in the standalone edition and no central player database. User-submitted queries are restricted to an on-device read-only practice database. Nonetheless, expensive SQL may consume CPU/memory until interrupted; a time limit is not a formal memory quota, and device-local saves are not encrypted or tamper-proof. Security must be reassessed if the game is ever converted back into a network service.')

h1('5. Database entities and ERD')
p('The complete entity relationship diagram covers <b>15 tables</b>: 3 content entities, 8 practice entities and 4 save/progress entities. Logical links across the three database files are distinguished from physically enforced SQLite foreign keys.')
rows_table([['Database','Tables'],['Content (3)','chapters, lessons, challenges'],['Practice (8)','student_registry, programs, students, subjects, enrollments, archived_student_records, support_requests, case_notes'],['Local saves (4)','players, player_challenge_status, challenge_attempts, player_progress']],[105,usable-105])
p('The full vector ERD is supplied separately as <b>ERD_COMPLETE.pdf</b> and <b>ERD_COMPLETE.svg</b>; the data dictionary includes individual columns, key constraints, and normalization rationale. The 15-table diagram is intentionally multi-page / large-format so foreign keys and attributes remain readable.')
h2('Relationships and normalization')
for s in ['A chapter contains many lessons; a lesson contains one or more challenges.','A shared student_registry anchors both students and archived_student_records using enforced foreign keys. Students reference programs; enrollments connect students and subjects. Support requests and case notes reference archived records.','A player has many challenge statuses and attempt records; chapter-level progress is keyed to player and chapter.','Key-based references promote 1NF/2NF/3NF, with documented exceptions: names in current/archive teaching snapshots are redundantly stored for backwards-compatible mission queries; chapter totals are derived cached values.']: b(s)

h1('6. Relational table dictionary')
p('The following table inventories the exact columns and declared SQLite types. Use the separate DATA_DICTIONARY_AND_NORMALIZATION.md for expanded explanations of purpose, defaults and key relationships.')
for dbtype,path in [('COURSE CONTENT',ROOT/'flutter_app/assets/database/content.sqlite'),('READ-ONLY PRACTICE DATA',ROOT/'flutter_app/assets/database/practice.sqlite')]:
    h2(dbtype)
    cn=sqlite3.connect(str(path))
    for (name,) in cn.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"):
        cols=cn.execute('PRAGMA table_info("%s")'%name).fetchall()
        definitions=', '.join(f'{c[1]} ({c[2] or "ANY"}{", PK" if c[5] else ""})' for c in cols)
        p(f'<b>{escape(name)}</b>: {escape(definitions)}','SmCustom')
    cn.close()
h2('LOCAL SAVE DATA')
cn=sqlite3.connect(':memory:');cn.executescript((ROOT/'database/offline/progress_schema.sql').read_text())
for (name,) in cn.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"):
    cols=cn.execute('PRAGMA table_info("%s")'%name).fetchall()
    definitions=', '.join(f'{c[1]} ({c[2] or "ANY"}{", PK" if c[5] else ""})' for c in cols)
    p(f'<b>{escape(name)}</b>: {escape(definitions)}','SmCustom')
cn.close()

h1('7. Content conversion and verification')
p('The offline database generator reads the historic MySQL schema/seed scripts, converts the required table records to SQLite, builds the normalized content and practice databases, and compares every original worked query with the challenge expected-answer data. This is a data-layer validation; it does not prove the Flutter UI itself works.')
rows_table([['Verified check','Evidence'],['Generated SQLite DBs','Python build_offline_databases.py executed successfully.'],['20 canonical mission queries','Each produced the expected projected columns and row results under SQLite.'],['SQLite foreign keys','Both bundled databases passed PRAGMA foreign_key_check.'],['Database file integrity','Both bundled databases passed PRAGMA integrity_check.'],['Full ERD generated','Graphviz outputs: DOT, SVG, PNG, PDF.']], [136,usable-136])
h2('Outstanding release gates')
for s in ['flutter pub get, flutter analyze, flutter test and compilation to Android APK and Windows executable.','Real-device phone keyboard, landscape layout, asset display, dialogue/music, app restart and persistent saves.','True offline/airplane-mode behavior; 20-mission progression and ability to complete the campaign from a fresh installation.','Release signing, antivirus scanning, dependency vulnerability review and repository artifact checks.']: b(s)
p('<b>Do not tell the professor these unrun checks passed.</b> Record their actual results, platform versions, APK/Windows checksums and test screenshots after the first successful release.','CallCustom')

h1('8. Demonstration and oral-defense guide')
h2('Suggested 7-minute demonstration')
for s in ['0:00-0:45 - Explain the learning objective: teach relational SQL through a Filipino campus narrative.','0:45-1:30 - Launch the app with Wi-Fi disconnected; explain embedded SQLite and local persistence.','1:30-2:15 - Choose Gabo or Jodi and open Mission 1; show lesson/objective and schema viewer.','2:15-3:25 - Execute an intentionally wrong SELECT, inspect feedback, then execute the canonical solution.','3:25-4:10 - Use a hint; show attempt counter, scoring and chapter progression.','4:10-5:10 - Restart the app and confirm the saved progress is present.','5:10-6:10 - Explain three SQLite databases, worker isolate and grading safety.','6:10-7:00 - Show the 15-table ERD, normalization, and why no Node.js/MySQL installation is necessary.']: b(s)
h2('Likely professor questions and defensible answers')
rows_table([['Question','Answer'],['Is this real SQL?','Yes. User SELECT queries execute in embedded SQLite against seeded relational tables.'],['Is SQLite the same as MySQL?','No. Both execute SQL but have different dialect/feature sets. All canonical missions were checked for SQLite compatibility.'],['Can learners alter score data with SQL?','The SQL worker has a read-only handle to the practice DB only; saves use a different connection and file.'],['Why no web server?','Native offline Android/Windows distribution is a requirement; removing server dependency simplifies installation.'],['Why store three DBs?','Separates course answers, query data and user progress, reducing accidental access to answer/save records.'],['How can you prove progress persists?','Inspect progress.sqlite and demonstrate a force-close/restart test on a real release build (pending until run).']], [145,usable-145],tiny=True)

h1('9. Source-code and artifact index')
rows_table([['Path','Technical responsibility'],['flutter_app/lib/api_service.dart','Local data service, SQLite transactions, SQL isolate and grading.'],['flutter_app/lib/offline_sql_safety.dart','Pre-execution single-SELECT restrictions.'],['flutter_app/lib/screens/','Presentation, story interactions, mission editor and navigation.'],['flutter_app/assets/database/','Seeded read-only course/practice SQLite databases plus save schema.'],['tools/build_offline_databases.py','Deterministic offline data conversion and 20-query equivalence validation.'],['tools/generate_offline_erd.py','ERD, data dictionary, normalization descriptions.'],['scripts/build_offline_release.ps1','Android and Windows build/testing pipeline for a Windows developer PC.'],['.github/workflows/offline-releases.yml','CI release build workflow for new GitHub repo.'],['backend/ and database/*.sql','Archived historical Express/MySQL implementation, not used by players.']], [171,usable-171],tiny=True)
p('For full implementation narrative, detailed data dictionary and up-to-date execution evidence, consult the other documentation files in docs/offline/.')
h1('10. Release and GitHub handoff')
p('The GitHub account connected during preparation was <b>euno-dev</b>, but no new repository was created or uploaded through the available connector actions. To create a private repo and push the source, use the repository instructions in GITHUB_REPOSITORY_AND_RELEASE.md. Once the code is pushed, the included GitHub Actions workflow can compile Android and Windows artifacts if its dependency resolution and tests succeed.')
p('The planned player deliverables are <b>Query_Kabayan_Android.apk</b> and <b>Query_Kabayan_Windows.zip</b>. These filenames are targets for the build script, not files included as successfully tested binaries in this submission.')
p('The developer source bundle contains no real credentials and retains prior source for academic traceability. It must be reviewed for third-party asset licensing before public publishing.')


doc.build(S,onFirstPage=footer,onLaterPages=footer)
print(f'Generated {DEST} ({DEST.stat().st_size:,} bytes)')
