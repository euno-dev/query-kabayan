#!/usr/bin/env python3
"""Extract a reproducible ERD/data dictionary from the actual SQLite schemas."""
import sqlite3, tempfile, subprocess, html
from pathlib import Path
from build_offline_databases import PROGRESS_SCHEMA

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'docs'/'offline'
OUT.mkdir(parents=True, exist_ok=True)
FILES={'Practice':ROOT/'flutter_app/assets/database/practice.sqlite',
       'Course Content':ROOT/'flutter_app/assets/database/content.sqlite'}
DBS={k:sqlite3.connect(path) for k,path in FILES.items()}
DBS['Local Saves']=sqlite3.connect(':memory:')
DBS['Local Saves'].executescript(PROGRESS_SCHEMA)
PALETTE={'Practice':('#F6F6F0','#277C79'), 'Course Content':('#FDF3DF','#AD7632'), 'Local Saves':('#F0F0FF','#6659A7')}

def table_info(conn, table):
    info=conn.execute(f'PRAGMA table_info("{table}")').fetchall()
    fks=conn.execute(f'PRAGMA foreign_key_list("{table}")').fetchall()
    ref={r[3]:f'{r[2]}.{r[4]}' for r in fks}
    return [(name, dtype, bool(pk), ref.get(name),bool(notnull)) for _,name,dtype,notnull,default,pk in info]

def tables(conn):
    return [r[0] for r in conn.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name")]

lines=['digraph QueryKabayanOffline {',
       'graph [rankdir=LR, bgcolor="white", nodesep=0.55, ranksep=1.0, splines=polyline, pad=0.25, fontname="DejaVu Sans"];',
       'node [shape=plaintext fontname="DejaVu Sans"]; edge [fontname="DejaVu Sans",fontsize=10,color="#586070",arrowsize=.75];']
for ix,(label, db) in enumerate(DBS.items()):
    bg,accent=PALETTE[label]
    lines.append(f'subgraph cluster_{ix} {{ label="{label.upper()} DATABASE"; labeljust=l; fontsize=19; fontname="DejaVu Sans"; fontcolor="{accent}"; color="{accent}"; style=rounded; margin=16;')
    for table in tables(db):
        node=f'{ix}_{table}'
        rows=[f'<TR><TD COLSPAN="3" BGCOLOR="{accent}"><FONT COLOR="white"><B>{html.escape(table)}</B></FONT></TD></TR>']
        for name,dtype,pk,fk,required in table_info(db,table):
            kind = 'PK' if pk else ('FK' if fk else '—')
            typ = dtype + ('' if required or pk else ' ?')
            rows.append(f'<TR><TD ALIGN="LEFT"><FONT COLOR="{accent}"><B>{kind}</B></FONT></TD><TD ALIGN="LEFT">{html.escape(name)}</TD><TD ALIGN="LEFT"><FONT POINT-SIZE="9">{html.escape(typ)}</FONT></TD></TR>')
        labelhtml='<TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="4" BGCOLOR="'+bg+'">'+''.join(rows)+'</TABLE>'
        lines.append(f'"{node}" [label=<{labelhtml}>];')
    lines.append('}')
    for table in tables(db):
        fks=db.execute(f'PRAGMA foreign_key_list("{table}")').fetchall()
        for _,_,to,fromcol,tocol,*_ in fks:
            # A single-column UNIQUE foreign key gives 0..1, not 0..many.
            unique_target = False
            for _, index_name, unique, *_ in db.execute(f'PRAGMA index_list("{table}")'):
                if unique:
                    keys = [row[2] for row in db.execute(f'PRAGMA index_info("{index_name}")')]
                    if keys == [fromcol]:
                        unique_target = True
                        break
            card = '0..1' if unique_target else '0..*'
            relation = 'one to optional one' if unique_target else 'one to many'
            lines.append(f'"{ix}_{to}" -> "{ix}_{table}" [label="{relation}",taillabel="1",headlabel="{card}",labeldistance=1.5];')
# Logical relationships across databases (not enforced by SQLite foreign keys)
lines.extend([
'"1_challenges" -> "2_player_challenge_status" [style=dashed,color="#B27B2D",label="challenge_id (logical)"];',
'"1_challenges" -> "2_challenge_attempts" [style=dashed,color="#B27B2D",label="challenge_id (logical)"];',
'"1_chapters" -> "2_player_progress" [style=dashed,color="#B27B2D",label="chapter_id (logical)"];',
'}'])
(OUT/'ERD_COMPLETE.dot').write_text('\n'.join(lines)+'\n', 'utf-8')
for fmt in ('svg','png','pdf'):
    cmd=['dot',f'-T{fmt}',str(OUT/'ERD_COMPLETE.dot'),'-o',str(OUT/f'ERD_COMPLETE.{fmt}')]
    if fmt=='png':cmd.insert(1,'-Gdpi=180')
    subprocess.run(cmd,check=True)

parts=['# Offline database — complete data dictionary\n',
       'Generated from the packaged SQLite database files and the runtime save schema. '
       '**PK** = primary key, **FK** = enforced foreign key within one SQLite file; '
       '**logical reference** = ID checked in application logic across separate SQLite files.\n']
for label,db in DBS.items():
    parts.append(f'## {label} database\n')
    parts.append(f'File: `{("practice.sqlite" if label=="Practice" else "content.sqlite" if label=="Course Content" else "progress.sqlite")}`\n')
    for table in tables(db):
        count='runtime save table' if label=='Local Saves' else f'{db.execute("SELECT count(*) FROM "+table).fetchone()[0]} starter rows'
        parts.append(f'### `{table}` ({count})\n')
        parts.append('| Column | SQLite type | Key | Nullable | Meaning |\n|---|---|---|---|---|')
        for name,dtype,pk,fk,notnull in table_info(db,table):
            key='PK' if pk else (f'FK → `{fk}`' if fk else '')
            notes={'expected_result_json':'Canonical result, JSON columns / rows / ordered',
                   'solution_sql':'Worked answer for the mission (locally inspectable)',
                   'solution_explanation':'Explanation presented after final failed attempt',
                   'submitted_sql':'Submitted SQL audit history, stored on this device',
                   'avatar_choice':'Gabo (boy) or Jodi (girl)',
                   'note_summary':'Fictional administrative note, not private correspondence',
                   'registry_id':'Stable person reference (registry primary key or child foreign key)'}.get(name,'')
            parts.append(f'| `{name}` | `{dtype}` | {key} | {"No" if pk or notnull else "Yes"} | {notes} |')
        parts.append('')
    parts.append('')
parts.extend([
'## Cross-file logical relationships\n',
'- `player_challenge_status.challenge_id` → `content.challenges.challenge_id`: N:1; checked by the Dart service, not a SQLite FK.\n',
'- `challenge_attempts.challenge_id` → `content.challenges.challenge_id`: N:1; checked by the Dart service, not a SQLite FK.\n',
'- `player_progress.chapter_id` → `content.chapters.chapter_id`: N:1; checked by the Dart service, not a SQLite FK.\n',
'- Practice dataset is intentionally independent from player state: learner SELECT cannot mutate saves.\n',
'- Within practice.sqlite, `students.registry_id` and `archived_student_records.registry_id` both have enforced FKs to `student_registry.registry_id`; this corrects the disconnected subgraphs in the previous ERD.\n',
'## Normalization summary\n',
'1. **1NF:** atomic columns and unique row identifiers; `enrollments` links student + subject rather than repeating subjects on `students`.\n',
'2. **2NF:** composite-key `player_challenge_status` stores facts about that full player–challenge pair.\n',
'3. **3NF:** lesson/chapter and support/archive relationships are key-based. `student_registry` provides a shared identity for current and archived records. The repeated name columns in student snapshots are an **intentional denormalization**, retained to preserve existing teaching queries.\n',
'4. **Derived summaries:** `player_progress` deliberately caches chapter totals and status, updated atomically by the game engine for fast progress display. This is a documented denormalization.\n',
'5. **Expected results:** `expected_result_json` is structured answer data for evaluation; storing JSON in content is a deliberate design tradeoff for fixed lessons, not a dynamic learner entity.\n',
])
(OUT/'DATA_DICTIONARY_AND_NORMALIZATION.md').write_text('\n'.join(parts),'utf-8')
print('ERD and dictionary generated:', ', '.join(tables(DBS['Practice'])) )
for db in DBS.values(): db.close()
