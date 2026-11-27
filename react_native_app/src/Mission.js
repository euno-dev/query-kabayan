import React, { useEffect, useRef, useState } from 'react';
import { Image, Keyboard, ScrollView, StyleSheet, Text, TextInput, View } from 'react-native';
import { cards } from './assets';
import { playMusic, sound } from './audio';
import story from './story.json';
import { Art, box, Button, C, fill, Label, Overlay, styles } from './ui';

export function Sql({ children, style }) {
  return <Label size={15} style={[{fontFamily: 'monospace'}, style]}>{children}</Label>;
}

export default function Mission({ game, index, exit, next, settings, keyboard, stageHeight }) {
  const mission = game.course[index];
  const id = mission.challenge_id;
  const [status, setStatus] = useState(null);
  const [query, setQuery] = useState(mission.starter_sql ?? '');
  const [dialog, setDialog] = useState(null);
  const [schema, setSchema] = useState([]);
  const [table, setTable] = useState(0);
  const [progress, setProgress] = useState([]);
  const [evidence, setEvidence] = useState(Math.max(0, index - 1));
  const [result, setResult] = useState(null);
  const [working, setWorking] = useState(false);
  const [error, setError] = useState('');
  const busy = useRef(false);
  const attemptCount = status?.attempts_used ?? 0;
  const hints = status?.hints_used ?? 0;
  const done = Boolean(status?.is_completed);
  useEffect(() => { game.status(id).then(setStatus).catch(e => setError(e.message)); }, [game, id]);
  useEffect(() => { playMusic(index >= 12 ? 'suspense' : 'gameplay'); }, [index]);
  async function act(work) {
    if (busy.current) return;
    busy.current = true;
    setWorking(true);
    setError('');
    try { await work(); }
    catch (err) { setError(err.message); }
    finally { setWorking(false); busy.current = false; }
  }
  function run() {
    Keyboard.dismiss();
    act(async () => {
      const answer = await game.execute(mission, query);
      setResult(answer);
      setStatus(answer.status);
      if (answer.correct != null) sound(answer.correct ? 'correct' : 'incorrect');
    });
  }
  function openSchema() {
    Keyboard.dismiss();
    act(async () => { setSchema(await game.getSchema()); setDialog('schema'); });
  }
  function openCase() {
    Keyboard.dismiss();
    act(async () => { setProgress(await game.progress()); setDialog('case'); });
  }
  const queryInput = <TextInput accessibilityLabel="SQL query" multiline disableFullscreenUI autoCorrect={false}
    autoCapitalize="none" spellCheck={false} editable={!done} maxLength={1000} allowFontScaling={false}
    cursorColor={C.sea} selectionColor="#365e65" placeholder="SELECT ..." placeholderTextColor="#a4c9c5"
    value={query} onChangeText={setQuery} style={[local.query, keyboard && {height: Math.max(54, stageHeight - 90)}]} />;
  const actions = <View style={styles.row}>
    <Button active onPress={working || done || !status ? null : run}>{working ? 'Running…' : '▶ Run query'}</Button>
    {keyboard ? <Button plain onPress={() => Keyboard.dismiss()}>Hide keyboard</Button> : <>
      <Button plain onPress={working || done || hints >= 2 || !status ? null : () => act(async () => {
        setStatus(await game.hint(id)); setDialog('hint');
      })}>Hint ({hints}/2)</Button>
      <Button plain onPress={done ? null : () => { sound(); setQuery(mission.starter_sql ?? ''); }}>↶ Reset query</Button>
    </>}
  </View>;
  return <View style={fill}>
    <Art name="workstation_pov" />
    <View style={[keyboard ? box(0, 0, 1280, stageHeight) : box(104, 28, 1072, 439), local.monitor]}>
      <View style={[local.toolbar, keyboard && {display: 'none'}]}>
        <Button plain onPress={exit}>← Title</Button>
        <Button plain onPress={openCase}>Case file</Button>
        <Button plain onPress={openSchema}>Schema</Button>
        <View style={{flex: 1}} />
        <Label>Case {String(index + 1).padStart(2, '0')} / 20</Label>
        <Text accessibilityLabel={Math.max(0, 5 - attemptCount) + ' attempts remaining'}
          style={{color: C.coral, fontFamily: 'sans-serif', fontSize: 24, letterSpacing: 4}}>
          {'♥︎'.repeat(Math.max(0, 5 - attemptCount))}{'♡'.repeat(attemptCount)}
        </Text>
        <Button plain onPress={settings}>⚙</Button>
      </View>
      <View style={local.columns}>
        <ScrollView style={[local.briefing, keyboard && {display: 'none'}]} contentContainerStyle={{gap: 11, padding: 14}}>
          <Label size={22}>{mission.title}</Label>
          <Label size={15}>{mission.briefing}</Label>
          <Label size={14} color={C.sea}>SQL objective</Label>
          <Label size={18}>{mission.objective}</Label>
          <Image source={cards.friends_photo} resizeMode="cover" style={{width: 184, height: 101}} />
          <Button onPress={() => setDialog('learn')}>Learn · {mission.concept}</Button>
        </ScrollView>
        <ScrollView style={{flex: 1, minWidth: 0}} keyboardShouldPersistTaps="handled"
          contentContainerStyle={{padding: keyboard ? 6 : 16, gap: 10}}>
          {!keyboard && <Label color={C.sea} size={14}>Computer lab · SQL workstation</Label>}
          {queryInput}{actions}
          {!keyboard && error ? <Label size={15} color={C.coral}>{error}</Label> : null}
          {hints > 0 && <View style={local.feedback}>
            {Array.from({length: hints}, (_, i) => <Label key={i} size={15}>{mission[`hint_${i + 1}`]}</Label>)}
          </View>}
          {done && <View style={local.feedback}>
            <Label>Score: {status.score} / {mission.max_score}</Label>
            <Button active onPress={next}>Continue the story</Button>
          </View>}
          {result && <View style={local.feedback}>
            <Label color={result.correct ? C.sea : C.coral}>{result.title}</Label>
            <Label size={15}>{result.message}</Label>
            {result.detail && <Sql>{result.detail}</Sql>}
            {result.result && <Result data={result.result} />}
          </View>}
          {!!status?.solution_revealed && <View style={local.feedback}>
            <Label color={C.sea}>Worked solution</Label>
            <Sql>{mission.solution_sql}</Sql>
            <Label size={15}>{mission.solution_explanation}</Label>
          </View>}
        </ScrollView>
      </View>
    </View>
    {!!dialog && <Overlay title={{schema:'Database schema', case:'Case File · The Records We Leave Behind',
      hint:'Clue', learn:mission.lesson_title}[dialog]} close={() => setDialog(null)}>
      {dialog === 'learn' && <>
        <Label color={C.sea}>{mission.concept}</Label>
        <Label>{mission.lesson_text}</Label>
        <Sql>{mission.example_sql}</Sql>
      </>}
      {dialog === 'hint' && Array.from({length: hints}, (_, i) =>
        <Label key={i}>Hint {i + 1} · {mission[`hint_${i + 1}`]}</Label>)}
      {dialog === 'schema' && <>
        <View style={{...styles.row, flexWrap: 'wrap'}}>
          {schema.map((item, i) => <Button key={item.name} active={i === table} onPress={() => setTable(i)}>{item.name}</Button>)}
        </View>
        {schema[table]?.columns.map(col => {
          const foreign = schema[table].references.find(ref => ref.from === col.name);
          return <Sql key={col.name}>{col.name}   {col.type}{col.pk ? '   PK' : ''}
            {foreign ? `   → ${foreign.table}.${foreign.to}` : ''}</Sql>;
        })}
      </>}
      {dialog === 'case' && <>
        <View style={{flexDirection: 'row', flexWrap: 'wrap', gap: 6}}>
          {story.evidence.map((entry, i) => <Button key={entry.title} active={i === evidence}
            onPress={() => setEvidence(i)}>{String(i + 1).padStart(2, '0')}</Button>)}
        </View>
        {progress.some(item => item.challenge_id === game.course[evidence].challenge_id && item.is_completed) ? <>
          <Label color={C.sea}>{story.acts[Math.floor(evidence / 4)]}</Label>
          <Label size={23}>{story.evidence[evidence].title}</Label>
          <Label>{story.evidence[evidence].fact}</Label>
          <Label color={C.sea}>What the records can’t tell us</Label>
          <Label>{story.evidence[evidence].limit}</Label>
          <Label color={C.sea}>Next investigative lead</Label>
          <Label>{story.evidence[evidence].nextLead}</Label>
        </> : <Label>Complete this mission to unlock its evidence.</Label>}
      </>}
    </Overlay>}
  </View>;
}

function Result({data}) {
  return <View>
    <Label size={14} color={C.sea}>{data.rowCount} row(s){data.rowCount > data.rows.length ? ' · first 200 shown' : ''}</Label>
    <ScrollView horizontal keyboardShouldPersistTaps="handled" style={{backgroundColor: C.editor, marginTop: 7}}>
      <View>
        {[data.columns, ...data.rows].map((row, i) => <View key={i} style={{flexDirection: 'row',
          backgroundColor: i % 2 ? '#1b292e' : C.editor}}>
          {row.map((value, j) => <Sql key={j} style={{width: 158, padding: 7, color: i === 0 ? C.sea : C.paper}}>
            {value == null ? 'NULL' : String(value)}
          </Sql>)}
        </View>)}
      </View>
    </ScrollView>
  </View>;
}

const local = StyleSheet.create({
  monitor: {backgroundColor: '#0e282b'},
  toolbar: {height: 51, flexDirection: 'row', alignItems: 'center', gap: 10, paddingHorizontal: 14,
    backgroundColor: '#14282e', borderBottomWidth: 1, borderBottomColor: C.rule},
  columns: {flex: 1, flexDirection: 'row', padding: 7, gap: 12},
  briefing: {width: 355, flexGrow: 0, flexShrink: 0, backgroundColor: '#13282c'},
  query: {backgroundColor: C.editor, fontFamily: 'monospace', fontSize: 17, color: C.paper,
    padding: 14, height: 112, textAlignVertical: 'top', borderRadius: 3},
  feedback: {backgroundColor: '#192c31', padding: 10, gap: 6},
});
