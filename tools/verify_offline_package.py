#!/usr/bin/env python3
"""Runnable offline data + asset smoke checks (not a substitute for Flutter tests)."""
from pathlib import Path
import sqlite3, re, tempfile, json
from collections import Counter

root=Path(__file__).resolve().parents[1]
assets=root/'flutter_app/assets'
checks=0

def ok(message):
    global checks
    checks+=1
    print(f'PASS {checks:02d} {message}')

for name in ('content.sqlite','practice.sqlite'):
    db=sqlite3.connect(assets/'database'/name)
    assert db.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
    assert db.execute('PRAGMA foreign_key_check').fetchall()==[]
    db.close()
    ok(f'{name}: integrity and foreign key checks')

content=sqlite3.connect(assets/'database/content.sqlite')
assert content.execute('select count(*) from challenges').fetchone()[0]==20
assert content.execute('select count(*) from lessons').fetchone()[0]==20
assert content.execute('select count(*) from chapters').fetchone()[0]==5
# Validate the same nested SELECT + row LIMIT shape as the Flutter isolate.
practice=sqlite3.connect(f'file:{(assets/'database/practice.sqlite').resolve()}?mode=ro',uri=True)
for mission, statement, expected_json in content.execute('SELECT challenge_id,solution_sql,expected_result_json FROM challenges ORDER BY challenge_id'):
    sql=statement.strip().rstrip(';')
    expected=json.loads(expected_json)
    result=practice.execute(f'SELECT * FROM ({sql}) AS learner_result LIMIT 501')
    columns=[item[0] for item in result.description]
    rows=[list(row) for row in result.fetchall()]
    assert columns == expected['columns'], f'Mission {mission}: projected columns differ'
    assert Counter(tuple(row) for row in rows)==Counter(tuple(row) for row in expected['rows']),f'Mission {mission}: actual answer rows differ'
    if expected.get('ordered'):
        assert rows==expected['rows'],f'Mission {mission}: ordering differs'
for mission, example, expected_json in content.execute(
        'SELECT challenge_id,example_sql,expected_result_json FROM challenges JOIN lessons USING(lesson_id)'):
    result = practice.execute(example)
    expected = json.loads(expected_json)
    same_columns = [column[0] for column in result.description] == expected['columns']
    same_rows = Counter(result.fetchall()) == Counter(tuple(row) for row in expected['rows'])
    assert not (same_columns and same_rows), f'Mission {mission}: lesson example supplies the answer'
ok('All 20 lesson examples execute and produce a different result from the assignment')
practice.close()
content.close()
ok('Five chapters, 20 lessons, 20 challenges; all 20 wrapped worker-style SQL solutions match')

# The app opens the learners' database read-only. Prove sqlite3 itself refuses writes.
path=(assets/'database/practice.sqlite').resolve()
db=sqlite3.connect(f'file:{path}?mode=ro',uri=True)
try:
    db.execute('UPDATE students SET first_name = ?', ('UNSAFE',))
    raise AssertionError('read-only connection unexpectedly permitted UPDATE')
except sqlite3.OperationalError as e:
    assert 'readonly' in str(e).lower(), str(e)
db.close()
ok('Learner practice database refuses UPDATE through read-only SQLite connection')

with tempfile.TemporaryDirectory() as temp:
    progress=sqlite3.connect(Path(temp)/'progress.sqlite')
    progress.executescript((assets/'database/progress_schema.sql').read_text())
    assert progress.execute('select player_id,display_name,avatar_choice from players').fetchone()==(1,'Gabo','boy')
    progress.execute('INSERT INTO player_challenge_status (player_id,challenge_id,attempts_used,score,is_completed) VALUES (1,1,1,90,1)')
    progress.execute('INSERT INTO challenge_attempts (player_id,challenge_id,submitted_sql,is_correct,attempt_number,hints_used,score_awarded) VALUES (1,1,?,1,1,0,90)',('SELECT 1',))
    progress.commit();progress.close()
    progress=sqlite3.connect(Path(temp)/'progress.sqlite')
    assert progress.execute('SELECT score FROM player_challenge_status WHERE player_id=1 AND challenge_id=1').fetchone()==(90,)
    assert progress.execute('SELECT count(*) FROM challenge_attempts').fetchone()[0]==1
    assert progress.execute('PRAGMA foreign_key_check').fetchall()==[]
    progress.close()
ok('Local save database creates, writes and retains progress after reopen')

pathfile=(root/'flutter_app/lib/asset_paths.dart').read_text()
asset_refs=set(re.findall(r"['\"](assets/art/[^'\"]+\.(?:png|jpg|webp))['\"]",pathfile))
assert asset_refs
missing=[x for x in asset_refs if not (assets/Path(x).relative_to('assets')).is_file()]
assert not missing, 'Missing artwork: '+', '.join(missing[:10])
ok(f'All {len(asset_refs)} referenced artwork assets exist')

sound=(root/'flutter_app/lib/audio_controller.dart').read_text()
audio_refs=set(re.findall(r"['\"]([a-z_-]+\.mp3)['\"]",sound))
missing=[x for x in audio_refs if not (assets/'audio'/x).is_file()]
assert not missing,'Missing audio: '+', '.join(missing)
ok(f'All {len(audio_refs)} soundtrack and effects references exist')

code='\n'.join(p.read_text(errors='ignore') for p in (root/'flutter_app/lib').rglob('*.dart'))
assert "package:http/" not in code and 'GoogleFonts.' not in code and '127.0.0.1' not in code
ok('Native Flutter runtime source has no HTTP package, GoogleFonts runtime call or localhost address')

for name in ('PROFESSOR_PROJECT_REPORT.pdf','ERD_COMPLETE.pdf','ERD_COMPLETE.svg','SYSTEM_ARCHITECTURE_AND_IMPLEMENTATION.md','DATA_DICTIONARY_AND_NORMALIZATION.md','TEST_PLAN_AND_RESULTS.md'):
    assert (root/'docs/offline'/name).is_file()
ok('Professor report, ERD and architecture/test documentation files exist')
print(f'COMPLETED: {checks} package/data/asset checks passed; Flutter compilation NOT tested.')
