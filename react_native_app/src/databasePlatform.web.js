import { Asset } from 'expo-asset';

const saveStore = 'saves';
const saveKey = 'progress.sqlite';
const sqliteUrl = name => new URL(`sqlite/${name}`, document.baseURI).href;

async function loadSqlite() {
  if (!globalThis.initSqlJs) {
    await new Promise((resolve, reject) => {
      const script = document.createElement('script');
      script.src = sqliteUrl('sql-wasm.js');
      script.onload = resolve;
      script.onerror = () => {
        script.remove();
        reject(Error('Could not load the browser SQLite engine.'));
      };
      document.head.appendChild(script);
    });
  }
  return globalThis.initSqlJs({locateFile: sqliteUrl});
}

async function fetchDatabase(moduleId) {
  const asset = Asset.fromModule(moduleId);
  const url = new URL(asset.uri, document.baseURI).href;
  const response = await fetch(url);
  if (!response.ok) throw Error('Could not load the game database.');
  return {url, bytes: new Uint8Array(await response.arrayBuffer())};
}

function connection(database) {
  return {
    execAsync: sql => database.run(sql),
    runAsync: (sql, ...parameters) => database.run(sql, parameters),
    getAllAsync: (sql, ...parameters) => {
      const statement = database.prepare(sql, parameters);
      try {
        const rows = [];
        while (statement.step()) rows.push(statement.getAsObject());
        return rows;
      } finally {
        statement.free();
      }
    },
    getFirstAsync(sql, ...parameters) {
      return this.getAllAsync(sql, ...parameters)[0] ?? null;
    },
  };
}

function openSaveStore() {
  return new Promise((resolve, reject) => {
    const request = indexedDB.open('query-kabayan-react', 1);
    request.onupgradeneeded = () => request.result.createObjectStore(saveStore);
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(Error('Could not open browser storage for your save.'));
    request.onblocked = () => reject(Error('Close the other game tab and try again.'));
  });
}

function openProgress(SQLite, storage) {
  function access(write, work) {
    return new Promise((resolve, reject) => {
      const transaction = storage.transaction(saveStore, write ? 'readwrite' : 'readonly');
      const store = transaction.objectStore(saveStore);
      let value;
      transaction.oncomplete = () => resolve(value);
      transaction.onabort = () => reject(transaction.error ?? Error('Could not save your progress.'));
      const request = store.get(saveKey);
      request.onsuccess = async () => {
        // Every mutation reads and writes the SQLite bytes in the same IndexedDB
        // transaction, which also serializes simultaneous writes from other tabs.
        let database;
        try {
          database = new SQLite.Database(request.result);
          database.run('PRAGMA foreign_keys=ON');
          value = await work(connection(database));
          if (write) store.put(database.export(), saveKey);
        } catch (error) {
          reject(error);
          transaction.abort();
        } finally {
          database?.close();
        }
      };
    });
  }
  return {
    execAsync: sql => access(true, db => db.execAsync(sql)),
    runAsync: (sql, ...parameters) => access(true, db => db.runAsync(sql, ...parameters)),
    getFirstAsync: (sql, ...parameters) => access(false, db => db.getFirstAsync(sql, ...parameters)),
    getAllAsync: (sql, ...parameters) => access(false, db => db.getAllAsync(sql, ...parameters)),
    withExclusiveTransactionAsync: work => access(true, work),
  };
}

function queryInWorker(practiceUrl, sql) {
  return new Promise((resolve, reject) => {
    const worker = new Worker(sqliteUrl('learner-query.js'));
    let timeout = setTimeout(() => finish(Error('Could not start the browser SQL engine.')), 20000);
    function finish(error, result) {
      clearTimeout(timeout);
      worker.terminate();
      if (error) reject(error);
      else resolve(result);
    }
    worker.onerror = () => finish(Error('Could not start the browser SQL engine.'));
    worker.onmessage = ({data}) => {
      if (data.ready) {
        clearTimeout(timeout);
        timeout = setTimeout(() => finish(Error('Query time limit exceeded. Simplify your SELECT.')), 3000);
        worker.postMessage({sql});
      } else {
        finish(data.error ? Error(data.error) : null, data);
      }
    };
    worker.postMessage({practiceUrl});
  });
}

export async function openDatabases() {
  const [SQLite, content, practice, storage] = await Promise.all([
    loadSqlite(),
    fetchDatabase(require('../assets/database/content.sqlite')),
    fetchDatabase(require('../assets/database/practice.sqlite')),
    openSaveStore(),
  ]);
  return {
    content: connection(new SQLite.Database(content.bytes)),
    practice: connection(new SQLite.Database(practice.bytes)),
    save: openProgress(SQLite, storage),
    evaluate: sql => queryInWorker(practice.url, sql),
  };
}
