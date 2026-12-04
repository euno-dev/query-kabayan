const {copyFileSync, mkdirSync} = require('node:fs');
const {dirname, join} = require('node:path');

const source = dirname(require.resolve('sql.js'));
const destination = join(__dirname, '..', 'public', 'sqlite');
mkdirSync(destination, {recursive: true});
for (const filename of ['sql-wasm.js', 'sql-wasm.wasm']) {
  copyFileSync(join(source, filename), join(destination, filename));
}
