'use strict';
// Starts the REAL server.js as a child process, pointed at a closed database port,
// so this needs no MySQL. Verifies the API only listens on this computer by default.
const { test, after } = require('node:test');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const http = require('node:http');
const net = require('node:net');
const os = require('node:os');
const path = require('node:path');

const SERVER = path.join(__dirname, '..', 'server.js');
const children = [];
after(() => { for (const c of children) c.kill(); });

function freePort() {
  return new Promise((resolve, reject) => {
    const s = net.createServer();
    s.once('error', reject);
    s.listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => resolve(port)); });
  });
}

function startServer(extraEnv = {}) {
  return new Promise(async (resolve, reject) => {
    const port = await freePort();
    const child = spawn(process.execPath, [SERVER], {
      cwd: os.tmpdir(), // so dotenv cannot pick up a real .env
      env: { ...process.env, PORT: String(port), DB_HOST: '127.0.0.1', DB_PORT: '1',
             APP_DB_USER: 'x', APP_DB_PASSWORD: 'x', PRACTICE_DB_USER: 'x', PRACTICE_DB_PASSWORD: 'x', ...extraEnv },
    });
    children.push(child);
    const timer = setTimeout(() => reject(new Error('server did not start within 10 s')), 10000);
    child.stdout.on('data', (d) => { if (String(d).includes('listening')) { clearTimeout(timer); resolve({ child, port, banner: String(d) }); } });
    child.once('exit', (code) => { clearTimeout(timer); reject(new Error('server exited early, code ' + code)); });
  });
}

function getJson(host, port, urlPath) {
  return new Promise((resolve, reject) => {
    http.get({ host, port, path: urlPath, timeout: 5000 }, (res) => {
      let body = ''; res.on('data', (d) => (body += d));
      res.on('end', () => { try { resolve({ status: res.statusCode, json: JSON.parse(body) }); } catch (e) { reject(e); } });
    }).on('error', reject);
  });
}

function connectResult(host, port) {
  return new Promise((resolve) => {
    const s = net.connect({ host, port, timeout: 3000 });
    s.once('connect', () => { s.destroy(); resolve('connected'); });
    s.once('error', (e) => resolve(e.code || 'error'));
    s.once('timeout', () => { s.destroy(); resolve('timeout'); });
  });
}

const lanIp = Object.values(os.networkInterfaces()).flat().find((i) => i && i.family === 'IPv4' && !i.internal)?.address;

test('API answers on 127.0.0.1 and reports DB problems as 503 (no MySQL needed)', async () => {
  const { port, banner } = await startServer({ API_HOST: '' }); // '' = use the default even if a real .env sets API_HOST
  assert.match(banner, /127\.0\.0\.1/);
  const { status, json } = await getJson('127.0.0.1', port, '/api/health');
  assert.equal(status, 503);
  assert.equal(json.api, 'ok');
  assert.notEqual(json.appDatabase, 'ok');
  assert.notEqual(json.practiceDatabase, 'ok');
});

test('API is NOT reachable through this computer\'s LAN address by default', { skip: !lanIp && 'no non-loopback IPv4 address on this machine' }, async () => {
  const { port } = await startServer({ API_HOST: '' });
  assert.equal(await connectResult('127.0.0.1', port), 'connected');
  assert.equal(await connectResult(lanIp, port), 'ECONNREFUSED');
});

test('API_HOST=0.0.0.0 deliberately opens LAN access (proves the default is what protects it)', { skip: !lanIp && 'no non-loopback IPv4 address on this machine' }, async () => {
  const { port } = await startServer({ API_HOST: '0.0.0.0' });
  assert.equal(await connectResult(lanIp, port), 'connected');
});

// ---- request-body errors are the client's fault (400/413), not a server crash (500) ----
function postRaw(port, urlPath, body, contentType = 'application/json') {
  return new Promise((resolve, reject) => {
    const req = http.request({ host: '127.0.0.1', port, path: urlPath, method: 'POST', timeout: 5000,
      headers: { 'Content-Type': contentType, 'Content-Length': Buffer.byteLength(body) } }, (res) => {
      let b = ''; res.on('data', (d) => (b += d));
      res.on('end', () => { try { resolve({ status: res.statusCode, json: JSON.parse(b) }); } catch (e) { reject(e); } });
    });
    req.on('error', reject); req.end(body);
  });
}

test('malformed JSON gets HTTP 400, not 500', async () => {
  const { port } = await startServer({ API_HOST: '' });
  const r = await postRaw(port, '/api/challenges/1/execute', '{bad json');
  assert.equal(r.status, 400);
  assert.equal(r.json.error, 'BAD_REQUEST');
});

test('an oversized request body gets HTTP 413, not 500', async () => {
  const { port } = await startServer({ API_HOST: '' });
  const r = await postRaw(port, '/api/challenges/1/execute', JSON.stringify({ playerId: 1, sql: 'x'.repeat(30000) }));
  assert.equal(r.status, 413);
  assert.equal(r.json.error, 'TOO_LARGE');
});
