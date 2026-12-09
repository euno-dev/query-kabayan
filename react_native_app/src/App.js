import React, { useEffect, useEffectEvent, useRef, useState } from 'react';
import { Animated, AppState, BackHandler, Easing, Image, Keyboard, Platform, Pressable, StatusBar, StyleSheet, useWindowDimensions, View } from 'react-native';
import { useFonts } from 'expo-font';
import { setVisibilityAsync } from 'expo-navigation-bar';
import { cards } from './assets';
import { activateAudio, audioSettings, configureAudio, playMusic, sound } from './audio';
import { openGame } from './database';
import Mission from './Mission';
import Story from './Story';
import { Art, box, Button, C, fill, Label, Overlay, Portrait, styles } from './ui';
import VolumeSlider, { VolumeSliderStyles } from './VolumeSlider';

function hideNavigationBar() {
  if (Platform.OS === 'android') setVisibilityAsync('hidden').catch(() => {});
}

export default function App() {
  const [fontsReady] = useFonts({Silkscreen: require('../assets/Silkscreen-Regular.ttf')});
  const {width, height: windowHeight} = useWindowDimensions();
  const [keyboardTop, setKeyboardTop] = useState(null);
  const [stage, setStage] = useState('home');
  const [dialog, setDialog] = useState(null);
  const [game, setGame] = useState(null);
  const [records, setRecords] = useState([]);
  const [avatar, setAvatar] = useState('boy');
  const [photo, setPhoto] = useState(null);
  const [mission, setMission] = useState(0);
  const [chapter, setChapter] = useState(0);
  const [recap, setRecap] = useState(false);
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const [levels, setLevels] = useState(audioSettings);
  const entrance = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    if (levels.reducedMotion) { entrance.setValue(1); return; }
    entrance.setValue(0);
    const motion = Animated.timing(entrance, {
      toValue: 1, duration: 480, easing: Easing.out(Easing.cubic), useNativeDriver: Platform.OS !== 'web',
    });
    motion.start();
    return () => motion.stop();
  }, [entrance, stage, levels.reducedMotion]);

  async function load() {
    setError('');
    try {
      const service = await openGame();
      setRecords(await service.progress());
      setGame(service);
    } catch (err) { setError(err.message); }
  }
  useEffect(() => {
    load();
    hideNavigationBar();
    const state = AppState.addEventListener('change', status => {
      activateAudio(status === 'active');
      if (status === 'active') hideNavigationBar();
    });
    const show = Keyboard.addListener('keyboardDidShow', event => setKeyboardTop(event.endCoordinates.screenY));
    const hide = Keyboard.addListener('keyboardDidHide', () => {
      setKeyboardTop(null);
      hideNavigationBar();
    });
    return () => { state.remove(); show.remove(); hide.remove(); };
  }, []);
  useEffect(() => {
    if (stage === 'home' || stage === 'setup') playMusic('after_class');
    if (stage === 'complete') playMusic('emotional');
  }, [stage]);
  function home() {
    Keyboard.dismiss();
    setDialog(null);
    game?.progress().then(setRecords).catch(e => setError(e.message));
    setStage('home');
  }
  function openSettings() {
    Keyboard.dismiss();
    setDialog('settings');
  }
  const backToTitle = useEffectEvent(() => {
    if (stage === 'home') return false;
    home();
    return true;
  });
  useEffect(() => {
    if (Platform.OS !== 'android') return;
    const back = BackHandler.addEventListener('hardwareBackPress', () => backToTitle());
    return () => back.remove();
  }, []);
  async function openSetup(restart = false) {
    if (busy || !game) return;
    sound();
    setBusy(true);
    try {
      if (restart) { await game.reset(); setRecords([]); }
      const saved = await game.profile();
      setAvatar(saved.avatar_choice);
      setPhoto(saved.photo_face_up == null ? null : Boolean(saved.photo_face_up));
      setDialog(null);
      setStage('setup');
    } catch (err) { setError(err.message); }
    finally { setBusy(false); }
  }
  async function begin() {
    if (busy) return;
    sound();
    setBusy(true);
    try {
      await game.selectAvatar(avatar);
      const progress = await game.progress();
      const open = game.course.findIndex(item => !progress.some(row => row.challenge_id === item.challenge_id && row.is_completed));
      setRecords(progress);
      if (open < 0) setStage('complete');
      else {
        setMission(open);
        setChapter(open);
        setRecap(open > 0);
        setStage('story');
      }
    } catch (err) { setError(err.message); }
    finally { setBusy(false); }
  }
  function continueStory() { setChapter(mission + 1); setRecap(false); setStage('story'); }
  async function storyDone() {
    if (chapter === 0 || recap) {
      setRecap(false);
      setStage('mission');
    } else if (mission + 1 < game.course.length) {
      setMission(mission + 1);
      setStage('mission');
    } else {
      setRecords(await game.progress());
      setStage('complete');
    }
  }
  async function savePhoto(value) { await game.savePhoto(value); setPhoto(value); }
  const name = avatar === 'girl' ? 'Jodi' : 'Gabo';
  const editorMode = keyboardTop != null && stage === 'mission';
  const height = editorMode ? Math.min(windowHeight, keyboardTop) : windowHeight;
  const scale = editorMode ? width / 1280 : Math.min(width / 1280, height / 720);
  const stageHeight = editorMode ? height / scale : 720;
  const score = records.reduce((total, row) => total + row.score, 0);
  const leaving = dialog === 'leave-title' || dialog === 'quit';
  const settingsOpen = dialog === 'settings';
  return <View style={{flex: 1, backgroundColor: C.editor, overflow: 'hidden'}}>
    <StatusBar hidden />
    <View style={{
      position: 'absolute', width: 1280, height: stageHeight,
      left: (width - 1280) / 2, top: (height - stageHeight) / 2,
      transform: [{scale}], backgroundColor: C.ink, overflow: 'hidden',
    }}>
      {fontsReady && <Animated.View style={[fill, {opacity: entrance,
        transform: [{translateX: entrance.interpolate({inputRange: [0, 1], outputRange: [15, 0]})}]}]}>
        {stage === 'home' && <>
          <Art name="title" />
          <View style={[fill, {backgroundColor: '#18242b18'}]} />
          <View style={box(66, 62, 650, 100)}>
            <Label size={50}>Query, Kabayan!</Label>
            <Label size={18} color={C.sea}>The Records We Leave Behind</Label>
          </View>
          <View style={{position: 'absolute', left: 56, bottom: 68, alignItems: 'flex-start'}}>
            <Button plain size={24} onPress={!game || busy ? null : () => openSetup()}>
              {records.some(row => row.attempts_used || row.hints_used) ? 'Continue case' : 'Start game'}
            </Button>
            <Button plain size={24} onPress={!game || busy ? null : () => setDialog('restart')}>Restart case</Button>
            <Button plain size={24} onPress={() => setDialog('help')}>How to play</Button>
            <Button plain size={24} onPress={openSettings}>Settings</Button>
            <Button plain size={24} onPress={() => setDialog('credits')}>Credits</Button>
            {!game && <Label size={15} color={C.sea}>{error ? 'Local data unavailable' : 'Opening local database…'}</Label>}
            {error && <><Label color={C.coral} size={14}>{error}</Label><Button plain onPress={load}>Retry</Button></>}
          </View>
        </>}
        {stage === 'setup' && <>
          <Art name="setup" />
          <View style={[box(0, 0, 445, 720), {backgroundColor: '#18242bd9'}]} />
          <View style={[box(56, 94, 350, 560), {gap: 29, alignItems: 'flex-start'}]}>
            <Image source={cards.friends_photo} style={{width: 180, height: 110, transform: [{rotate: '-3deg'}], borderWidth: 6, borderColor: '#eae0cb'}} />
            <Label size={42}>Choose your perspective</Label>
            <Label size={23} style={{lineHeight: 31}}>{avatar === 'girl'
              ? '“Tabingi na naman. May tape pa kaya sa drawer ni Eli?”'
              : '“Teka, tabingi yung banner. Kita sa litrato, ’no?”'}</Label>
            <Button style={{minWidth: 224, minHeight: 54}} onPress={busy ? null : begin}>{busy ? 'Saving…' : 'Play as ' + name}</Button>
            {error ? <Label color={C.coral}>{error}</Label> : null}
          </View>
          {[['boy', 'Gabo'], ['girl', 'Jodi']].map(([value, character], i) =>
            <Pressable key={value} accessibilityRole="button" accessibilityLabel={character}
              accessibilityState={{selected: avatar === value}} style={box(430 + i * 412, 200, 398, 482)}
              onPress={() => { sound(); setAvatar(value); }}>
              <Portrait name={character.toLowerCase()} expression="front" right={i === 1} style={box(4, 0, 390, 460)} />
              <View style={[styles.button, avatar === value && styles.selected,
                {position: 'absolute', bottom: 0, alignSelf: 'center', borderRadius: 18}]}>
                <Label size={25}>{character}</Label>
              </View>
            </Pressable>)}
        </>}
        {stage === 'story' && <Story key={chapter + '-' + recap} chapter={chapter} recap={recap} avatar={avatar}
          photo={photo} savePhoto={savePhoto} done={storyDone} settings={openSettings} />}
        {stage === 'mission' && <Mission key={mission} game={game} index={mission} exit={home}
          keyboard={editorMode} stageHeight={stageHeight} next={continueStory} settings={openSettings} />}
        {stage === 'complete' && <>
          <Art name="complete" />
          <View style={[fill, {backgroundColor: '#18242b8e'}]} />
          <View style={[box(92, 92, 1096, 496), styles.section, {flexDirection: 'row', gap: 35}]}>
            <View style={{width: 486, gap: 15}}>
              <Image source={cards.friends_photo} style={{width: 486, height: 282}} resizeMode="contain" />
              <Label color={C.sea}>“Some records end. The promises we keep go on.”</Label>
            </View>
            <View style={{flex: 1, gap: 15}}>
              <Label size={35}>For Eli</Label>
              <Label size={19}>Twenty investigations brought the friends closer to the truth. The roster could not tell Eli’s whole story. His kindness, his struggles, and his unfinished peer-support proposal live on in the people who remember him.</Label>
              <Label size={18}>Gabo, Jodi and Miguel choose to carry his promise forward— not by rewriting the past, but by showing up for the next student who needs help.</Label>
              <Label size={21} color={C.sea}>Your investigation score</Label>
              <Label size={37} color={C.sea}>{score} / 2000</Label>
              <Label size={15}>Score measures SQL practice, not the worth of the story you uncovered.</Label>
              <Button onPress={() => setDialog('scores')}>View mission scores</Button>
            </View>
          </View>
          <Button style={box(478, 644, 324, 47)} onPress={home}>Return to title</Button>
        </>}
        {dialog && !settingsOpen && <Overlay title={{restart:'Restart case', help:'How to play',
          credits:'Credits', scores:'Mission scores', 'leave-title':'Return to the title screen?',
          quit:'Quit the game?'}[dialog]} close={() => setDialog(leaving ? 'settings' : null)}>
          {dialog === 'restart' && <>
            <Label>Start the case again? This clears your local progress, scores and choices.</Label>
            <Button onPress={busy ? null : () => openSetup(true)}>Restart case</Button>
          </>}
          {dialog === 'help' && <>
            <Label>Pick Gabo or Jodi, tap to reveal and advance dialogue, and follow the DAVSU case through 20 SQL missions.</Label>
            <Label>Read the objective and Learn notes. Use Schema to find table and column names, then write a single SELECT query.</Label>
            <Label>Each mission starts at 100 points. Wrong attempts cost 10 and hints cost 15. After five attempts, the worked solution unlocks the next story scene.</Label>
          </>}
          {dialog === 'credits' && <Label>Query, Kabayan! · The Records We Leave Behind. An offline SQL visual novel set at the fictional DAVSU.</Label>}
          {leaving && <>
            <Label>You can continue from your last saved checkpoint.</Label>
            <View style={styles.row}>
              <Button onPress={() => setDialog('settings')}>Cancel</Button>
              <Button onPress={dialog === 'leave-title' ? home : () => {
                setDialog(null);
                BackHandler.exitApp();
              }}>{dialog === 'leave-title' ? 'Back to Title' : 'Quit Game'}</Button>
            </View>
          </>}
          {dialog === 'scores' && game.course.map(item => <Label key={item.challenge_id}>
            {item.title} · {records.find(row => row.challenge_id === item.challenge_id)?.score ?? 0} / {item.max_score}
          </Label>)}
        </Overlay>}
      </Animated.View>}
    </View>
    {fontsReady && settingsOpen && <Overlay compact close={() => setDialog(null)}>
      <VolumeSliderStyles />
      <Label color={C.sea} size={14}>DAVSU  ·  Game settings</Label>
      <Label size={25} style={settingsStyles.heading}>Sounds &amp; comfort</Label>
      {[['music', 'Background music'], ['effects', 'Sound effects']].map(([key, label]) =>
        <View key={key}>
          <Label size={13}>{label}  {Math.round(levels[key] * 100)}%</Label>
          <VolumeSlider label={label} value={levels[key]}
            onChange={value => setLevels(configureAudio({[key]: value}))} />
        </View>)}
      <Pressable style={settingsStyles.motion} accessibilityRole="switch"
        accessibilityLabel="Reduce screen shake and motion"
        accessibilityState={{checked: levels.reducedMotion}}
        onPress={() => setLevels(configureAudio({reducedMotion: !levels.reducedMotion}))}>
        <Label size={14} style={settingsStyles.motionLabel}>Reduce screen shake and motion</Label>
        <View style={[settingsStyles.switchTrack, levels.reducedMotion && settingsStyles.switchOn]}>
          <View style={[settingsStyles.switchThumb, levels.reducedMotion && settingsStyles.switchThumbOn]} />
        </View>
      </Pressable>
      <View style={settingsStyles.actions}>
        {stage !== 'home' && <Button onPress={() => setDialog('leave-title')}>Back to Title</Button>}
        {Platform.OS === 'android' && <Button onPress={() => setDialog('quit')}>Quit Game</Button>}
        <Button onPress={() => setDialog(null)}>Done</Button>
      </View>
    </Overlay>}
  </View>;
}

const settingsStyles = StyleSheet.create({
  heading: {marginTop: 5, marginBottom: 16},
  motion: {flexDirection: 'row', alignItems: 'center', minHeight: 50, gap: 10},
  motionLabel: {flex: 1},
  switchTrack: {width: 52, height: 32, borderRadius: 16, borderWidth: 2, borderColor: C.rule,
    backgroundColor: '#36444b', justifyContent: 'center', paddingHorizontal: 6},
  switchOn: {backgroundColor: C.sea, borderColor: C.sea, alignItems: 'flex-end', paddingHorizontal: 3},
  switchThumb: {width: 16, height: 16, borderRadius: 8, backgroundColor: '#819398'},
  switchThumbOn: {width: 22, height: 22, borderRadius: 11, backgroundColor: '#365e65'},
  actions: {marginTop: 10, gap: 8},
});
