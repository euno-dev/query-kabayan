/* global initSqlJs */
let practice;

self.onmessage = async ({data}) => {
  try {
    if (!practice) {
      importScripts('sql-wasm.js');
      const [SQLite, response] = await Promise.all([
        initSqlJs({locateFile: filename => new URL(filename, self.location.href).href}),
        fetch(data.practiceUrl),
      ]);
      if (!response.ok) throw Error('Could not open the practice database.');
      practice = new SQLite.Database(new Uint8Array(await response.arrayBuffer()));
      practice.run('PRAGMA query_only=ON; PRAGMA trusted_schema=OFF');
      self.postMessage({ready: true});
      return;
    }

    const statement = practice.prepare(data.sql);
    try {
      const columns = statement.getColumnNames();
      const rows = [];
      while (statement.step()) {
        rows.push(statement.get().map(value => {
          if (value instanceof Uint8Array) return '[binary data]';
          if (typeof value === 'string' && value.length > 300) return `${value.slice(0, 300)}…`;
          return value;
        }));
      }
      self.postMessage({columns, rows});
    } finally {
      statement.free();
      practice.close();
    }
  } catch (error) {
    self.postMessage({error: error.message});
  }
};
