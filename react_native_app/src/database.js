import { importDatabaseFromAssetAsync, openDatabaseAsync } from 'expo-sqlite';
import { grade, validate } from './grading';
import schema from './progressSchema.json';

let opening;
export function openGame() {
  opening ??= open().catch(error => {
    opening = null;
    throw error;
  });
  return opening;
}

async function open() {
  await importDatabaseFromAssetAsync('content.sqlite', {
    assetId: require('../assets/database/content.sqlite'), forceOverwrite: true,
  });
  await importDatabaseFromAssetAsync('practice.sqlite', {
    assetId: require('../assets/database/practice.sqlite'), forceOverwrite: true,
  });
  const content = await openDatabaseAsync('content.sqlite');
  const practice = await openDatabaseAsync('practice.sqlite');
  const save = await openDatabaseAsync('progress.sqlite');
  await content.execAsync('PRAGMA query_only=ON');
  await practice.execAsync('PRAGMA query_only=ON; PRAGMA trusted_schema=OFF');
  await save.execAsync('PRAGMA foreign_keys=ON');
  if (!(await save.getFirstAsync("SELECT name FROM sqlite_schema WHERE name='players'"))) {
    await save.withExclusiveTransactionAsync(db => db.execAsync(schema));
  }
  const course = await content.getAllAsync(
    'SELECT c.*,l.chapter_id,l.title AS lesson_title,l.concept,l.lesson_text,l.example_sql ' +
    'FROM challenges c JOIN lessons l ON c.lesson_id=l.lesson_id ORDER BY c.challenge_id',
  );
  if (course.length !== 20) throw Error('Expected 20 offline missions.');

  const profile = () => save.getFirstAsync('SELECT * FROM players WHERE player_id=1');
  const progress = () => save.getAllAsync('SELECT * FROM player_challenge_status WHERE player_id=1');
  const status = async (id, db = save) => await db.getFirstAsync(
    'SELECT * FROM player_challenge_status WHERE player_id=1 AND challenge_id=?', id,
  ) ?? { attempts_used: 0, hints_used: 0, score: 0, is_completed: 0, solution_revealed: 0 };
  const ensureStatus = (db, id) => db.runAsync(
    'INSERT OR IGNORE INTO player_challenge_status (player_id,challenge_id) VALUES (1,?)', id,
  );
  async function getSchema() {
    const tables = await practice.getAllAsync(
      "SELECT name FROM sqlite_schema WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    return Promise.all(tables.map(async ({name}) => ({
      name,
      columns: await practice.getAllAsync('SELECT * FROM pragma_table_info(?)', name),
      references: await practice.getAllAsync('SELECT * FROM pragma_foreign_key_list(?)', name),
    })));
  }
  async function execute(mission, input) {
    const id = mission.challenge_id;
    let sql;
    try { sql = validate(input); } catch (error) {
      return { title: 'Not allowed', message: error.message, status: await status(id) };
    }
    let columns;
    let rows;
    let feedback;
    try {
      const statement = await practice.prepareAsync(`SELECT * FROM (${sql}) LIMIT 501`);
      try {
        const result = await statement.executeForRawResultAsync();
        columns = await statement.getColumnNamesAsync();
        rows = await result.getAllAsync();
      } finally { await statement.finalizeAsync(); }
      feedback = grade(columns, rows, JSON.parse(mission.expected_result_json));
    } catch (error) {
      feedback = { title: 'SQL error', message: 'Check the schema, commas and quotes.', detail: error.message };
    }
    const correct = !feedback;
    let revealed = false;
    await save.withExclusiveTransactionAsync(async db => {
      await ensureStatus(db, id);
      const before = await status(id, db);
      if (before.is_completed) throw Error('Mission already finished.');
      const attempts = before.attempts_used + 1;
      revealed = !correct && attempts >= 5;
      const score = revealed ? Math.min(mission.max_score, 10) : correct
        ? Math.max(0, mission.max_score - before.attempts_used * 10 - before.hints_used * 15)
        : 0;
      await db.runAsync(
        'INSERT INTO challenge_attempts (player_id,challenge_id,submitted_sql,is_correct,attempt_number,hints_used,score_awarded) VALUES (1,?,?,?,?,?,?)',
        id, sql, Number(correct), attempts, before.hints_used, score,
      );
      await db.runAsync(
        'UPDATE player_challenge_status SET attempts_used=?,is_completed=?,solution_revealed=?,score=?,updated_at=CURRENT_TIMESTAMP WHERE player_id=1 AND challenge_id=?',
        attempts, Number(correct || revealed), Number(revealed), score, id,
      );
    });
    const result = rows ? { columns, rows: rows.slice(0, 200), rowCount: rows.length } : null;
    return {
      ...(revealed ? { title: 'Out of attempts - here is the worked solution', message: 'Read the solution and continue. You earn 10 points.' }
        : feedback ?? { title: 'Tama! Mission accomplished', message: 'Your query returned exactly the records we needed.' }),
      correct, result, status: await status(id),
    };
  }
  return {
    course, profile, progress, status, getSchema, execute,
    selectAvatar: avatar => save.runAsync('UPDATE players SET avatar_choice=?,display_name=? WHERE player_id=1', avatar, avatar === 'girl' ? 'Jodi' : 'Gabo'),
    savePhoto: faceUp => save.runAsync('UPDATE players SET photo_face_up=? WHERE player_id=1', Number(faceUp)),
    reset: () => save.withExclusiveTransactionAsync(db => db.execAsync(
      "DELETE FROM challenge_attempts; DELETE FROM player_challenge_status; DELETE FROM player_progress; UPDATE players SET display_name='Gabo',avatar_choice='boy',photo_face_up=NULL WHERE player_id=1;",
    )),
    hint: async id => {
      await save.withExclusiveTransactionAsync(async db => {
        await ensureStatus(db, id);
        await db.runAsync('UPDATE player_challenge_status SET hints_used=hints_used+1 WHERE player_id=1 AND challenge_id=? AND hints_used<2 AND is_completed=0', id);
      });
      return status(id);
    },
  };
}
