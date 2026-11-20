'use strict';
// End-to-end check against a RUNNING backend + seeded MySQL. Usage: npm run test:e2e   (from backend/)
// It plays through the game as the guest player and CHANGES the saved progress,
// so run database/05_reset_demo.sql afterwards. It is NOT part of `npm test`.
const BASE = process.env.API_BASE_URL || 'http://127.0.0.1:3000';
let failures = 0;
function check(name, cond, extra = '') {
  console.log(`${cond ? 'PASS' : 'FAIL'}  ${name}${cond ? '' : '  -> ' + extra}`);
  if (!cond) failures += 1;
}
async function call(method, path, body) {
  const res = await fetch(BASE + path, { method, headers: { 'Content-Type': 'application/json' }, body: body ? JSON.stringify(body) : undefined });
  return { status: res.status, data: await res.json() };
}
const exec = (id, sql) => call('POST', `/api/challenges/${id}/execute`, { playerId: 1, sql });

(async () => {
  let r = await call('GET', '/api/health');
  check('health ok', r.status === 200 && r.data.appDatabase === 'ok' && r.data.practiceDatabase === 'ok', JSON.stringify(r.data));
  r = await call('PUT', '/api/players/1/profile', { displayName: 'Tester', avatarChoice: 'girl' });
  check('profile saved', r.status === 200 && r.data.avatarChoice === 'girl');
  r = await call('PUT', '/api/players/1/profile', { displayName: '', avatarChoice: 'girl' });
  check('empty name rejected', r.status === 400);
  r = await call('GET', '/api/schema');
  check('schema lists 4 practice tables', r.data.tables && r.data.tables.length === 4 && !JSON.stringify(r.data).includes('sql_game_app'));
  r = await call('GET', '/api/chapters');
  check('chapter has 3 challenges', r.data.chapters[0].challenges.length === 3);
  r = await call('GET', '/api/challenges/1?playerId=1');
  check('challenge payload hides expected result and solution',
    r.status === 200 && !/expected_result|expectedResult|solution_sql|solution_explanation|solutionSql|"solution"|hint_1|hint_2/i.test(JSON.stringify(r.data)) && r.data.unlockedHints.length === 0, JSON.stringify(r.data).slice(0, 200));
  r = await call('GET', '/api/challenges/1/solution?playerId=1');
  check('solution locked before finishing', r.status === 403);

  // Mission 1
  r = await exec(1, 'SELECT * FROM students;');
  check('valid but wrong columns -> wrong_result with real rows', r.data.outcome === 'wrong_result' && r.data.result.rowCount === 20 && r.data.status.attemptsUsed === 1, JSON.stringify(r.data).slice(0, 300));
  r = await exec(1, 'DROP TABLE students');
  check('DROP rejected, no attempt used', r.data.outcome === 'rejected' && r.data.status.attemptsUsed === 1);
  r = await exec(1, 'SELECT * FROM sql_game_app.players');
  check('app database access rejected', r.data.outcome === 'rejected');
  r = await exec(1, 'SELECT 1; SELECT 2');
  check('multiple statements rejected', r.data.outcome === 'rejected');
  r = await exec(1, 'SELECT first_name, FROM students');
  check('syntax error -> sql_error', r.data.outcome === 'sql_error' && r.data.feedback.title === 'Syntax error' && r.data.status.attemptsUsed === 2, JSON.stringify(r.data.feedback));
  r = await exec(1, 'SELECT nickname FROM students');
  check('unknown column -> sql_error', r.data.outcome === 'sql_error' && r.data.feedback.title === 'Unknown column');
  r = await call('POST', '/api/challenges/1/hint', { playerId: 1 });
  check('hint 1 unlocked', r.status === 200 && r.data.hintNumber === 1 && r.data.status.hintsUsed === 1);
  r = await exec(1, "select first_name,\n last_name,\n city from `students`");
  check('equivalent correct query accepted; score = 100-30-15', r.data.outcome === 'correct' && r.data.status.score === 55 && r.data.status.isCompleted, JSON.stringify(r.data.status));
  r = await exec(1, 'SELECT first_name, last_name, city FROM students');
  check('replay after completion -> 409', r.status === 409);
  r = await call('GET', '/api/challenges/1/solution?playerId=1');
  check('solution visible after completion', r.status === 200 && !!r.data.solution.sql);

  // Mission 2: five failures reveal the solution
  for (let i = 1; i <= 5; i += 1) r = await exec(2, 'SELECT first_name, last_name, year_level FROM students WHERE year_level = 2');
  check('5th failed attempt reveals solution, reduced score 10', r.data.status.solutionRevealed && r.data.status.score === 10 && !!r.data.solution, JSON.stringify(r.data.status));

  // Mission 3: ordered comparison
  r = await exec(3, "SELECT student_id, first_name, last_name FROM students WHERE last_name LIKE 'S%' ORDER BY last_name DESC");
  check('right rows, wrong order -> wrong_result', r.data.outcome === 'wrong_result' && r.data.feedback.title.startsWith('Right rows'), JSON.stringify(r.data.feedback));
  r = await exec(3, "SELECT student_id, first_name, last_name FROM students WHERE last_name LIKE 's%' ORDER BY last_name ASC;");
  check('correct LIKE query accepted; score = 100-10', r.data.outcome === 'correct' && r.data.status.score === 90, JSON.stringify(r.data.status));

  r = await call('GET', '/api/progress/1');
  const ch = r.data.chapters[0];
  check('chapter progress updated (3 done, 155 points, completed)', ch.status === 'completed' && ch.completedChallenges === 3 && ch.totalScore === 155, JSON.stringify(ch));
  console.log(failures === 0 ? '\nALL CHECKS PASSED' : `\n${failures} CHECK(S) FAILED`);
  process.exit(failures === 0 ? 0 : 1);
})().catch((e) => { console.error('Smoke test crashed:', e.message); process.exit(2); });
