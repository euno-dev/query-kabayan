import { importDatabaseFromAssetAsync, openDatabaseAsync } from 'expo-sqlite';

export async function openDatabases() {
  await importDatabaseFromAssetAsync('content.sqlite', {
    assetId: require('../assets/database/content.sqlite'), forceOverwrite: true,
  });
  await importDatabaseFromAssetAsync('practice.sqlite', {
    assetId: require('../assets/database/practice.sqlite'), forceOverwrite: true,
  });
  const content = await openDatabaseAsync('content.sqlite');
  const practice = await openDatabaseAsync('practice.sqlite');
  const save = await openDatabaseAsync('progress.sqlite');

  async function evaluate(sql) {
    const statement = await practice.prepareAsync(sql);
    try {
      const result = await statement.executeForRawResultAsync();
      return {
        columns: await statement.getColumnNamesAsync(),
        rows: await result.getAllAsync(),
      };
    } finally {
      await statement.finalizeAsync();
    }
  }

  return {content, practice, save, evaluate};
}
