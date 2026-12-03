import React, { useEffect, useRef, useState } from 'react';
import { Image, Pressable, ScrollView, View } from 'react-native';
import { cards } from './assets';
import { playMusic, sound } from './audio';
import { stageStory } from './storyStage';
import story from './story.json';
import { Art, box, Button, C, fill, Label, Overlay, Portrait, styles } from './ui';

const heights = { cara_dela_cruz: 75, gabo: 62, jodi: 76, eli: 56, miguel_santos: 62, ms_liza_reyes: 71, aling_nene: 68 };
// Keep brightness, contrast, and saturation in sync with Flutter's scene_grade.dart.
const sceneGrades = {
  archive_ledger: [1.02, .96, .90],
  campus_day: [.99, .96, .94],
  canteen_help: [.98, .97, .92],
  classroom_clipboard: [1, .97, .84],
  courtyard_folder: [1.08, .93, 1],
  folder_string: [1.03, .95, .91],
  library_day: [.99, .97, .93],
  morning_memorial: [1.01, .97, .94],
  rainy_courtyard: [1.05, 1.02, 1.07],
  rainy_lab: [1.04, .97, 1],
  roster_lab: [1, .97, .91],
};
function sceneFilter(key) {
  const grade = sceneGrades[key];
  if (!grade) return undefined;
  const [brightness, contrast, saturate] = grade;
  return {filter: [{brightness}, {contrast}, {saturate}]};
}

const locations = {
  story_lab: 'Computer lab', campus_day: 'Main campus', campus_night: 'Evening campus',
  canteen_day: 'Canteen', classroom_day: 'Classroom', library_day: 'Library',
  corridor_day: 'Corridor', student_org_day: 'Student lounge', student_bedroom_day: 'Home',
  rainy_courtyard: 'Rainy courtyard', memorial: 'Memorial',
};
export default function Story({ chapter, recap, avatar, photo, savePhoto, done, settings }) {
  const [index, setIndex] = useState(0);
  const [instant, setInstant] = useState(false);
  const [count, setCount] = useState(0);
  const [menu, setMenu] = useState(null);
  const [choices, setChoices] = useState({});
  const [savingChoice, setSavingChoice] = useState(false);
  const [choiceError, setChoiceError] = useState(false);
  const choicePending = useRef(false);
  const beats = recap ? [
    {who: 'n', text: 'PREVIOUSLY AT DAVSU — The investigation continues.'},
    {who: 'n', text: story.recaps[chapter]},
    {who: 'p', text: 'We know which question comes next. Let’s continue.', mood: 'talk'},
  ] : story.chapters[chapter];
  const beat = beats[index];
  const stage = stageStory(beats, index, avatar, chapter, recap);
  const variant = avatar === 'girl' ? 1 : 0;
  const text = (photo == null ? null : (photo ? beat.photoUp : beat.photoDown)?.[variant]) ??
    (variant ? beat.jodi : beat.gabo) ?? beat.text;
  const line = Array.from(text);
  const paper = beat.who === 'e';
  const speaking = beat.who !== 'n' && !paper;
  const phone = Boolean(beat.chatSender);
  const choice = choices[index];
  const options = beat.choices ?? [];
  const reveal = instant || phone || count >= line.length;
  const height = options.length ? (speaking ? 310 : 334) : paper ? 196 : speaking ? 208 : 232;
  const bottom = paper ? 12 : speaking ? 24 : 0;
  const names = { p: avatar === 'girl' ? 'Jodi' : 'Gabo', f: avatar === 'girl' ? 'Gabo' : 'Jodi',
    m: 'Miguel', l: 'Ms. Liza', h: 'Eli (memory)', e: 'Eli (letter)',
    c: 'Cara', a: 'Aling Nene', v: 'First-year student' };

  useEffect(() => {
    setCount(0);
    if (instant || phone) return;
    const ticker = setInterval(() => setCount(value => {
      if (value + 2 >= line.length) clearInterval(ticker);
      return value + 2;
    }), 24);
    return () => clearInterval(ticker);
  }, [index, instant, phone, line.length]);
  useEffect(() => {
    playMusic(recap || beat.memory ? 'menu' : chapter >= 19 || ['memorial', 'rainy_courtyard'].includes(stage.background)
      ? 'emotional' : chapter >= 5 ? 'suspense' : 'menu');
  }, [chapter, recap, beat.memory, stage.background]);
  function advance() {
    if (reveal && options.length && !choice) return;
    sound();
    if (!reveal) setCount(line.length);
    else if (index === beats.length - 1) done();
    else { setCount(0); setIndex(index + 1); }
  }
  async function choose(option) {
    if (choicePending.current) return;
    choicePending.current = true;
    setSavingChoice(true);
    setChoiceError(false);
    try {
      if (option.photoFaceUp != null) await savePhoto(option.photoFaceUp);
      sound();
      setChoices(previous => ({...previous, [index]: option}));
    } catch {
      setChoiceError(true);
    } finally {
      choicePending.current = false;
      setSavingChoice(false);
    }
  }
  const hasPortrait = stage.slots.some(Boolean);
  const face = stage.active === stage.slots[0] ? .17 : stage.active === stage.slots[1] ? .83
    : stage.illustrated[stage.active] ?? .5;
  const bubbleWidth = hasPortrait ? 670 : options.length ? 900 : 758;
  const bubbleLeft = hasPortrait ? (1280 - bubbleWidth) / 2 : Math.max(30, Math.min(1250 - bubbleWidth, face * 1280 - bubbleWidth / 2));
  const title = names[beat.who] ?? `DAVSU · ${locations[stage.background] ?? 'Campus'}`;
  let chatStart = index;
  while (chatStart > 0 && beats[chatStart - 1].chatSender) chatStart--;

  return <View style={fill}>
    <Art name={stage.background} style={sceneFilter(stage.background)} />
    {stage.art && (stage.fullScene
      ? <Art source={cards[stage.art]} style={sceneFilter(stage.art)} />
      : <View style={[box(300, 45, 680, 720 - height - 65), {backgroundColor: '#e3d8c2', padding: 7}]}>
          <Image source={cards[stage.art]} resizeMode="contain"
            style={[{width: '100%', height: '100%'}, sceneFilter(stage.art)]} />
        </View>)}
    {stage.slots.map((name, slot) => {
      if (!name) return null;
      const width = 312 * 110 / (heights[name] ?? 65);
      const limit = name === 'cara_dela_cruz' ? 575 : 700;
      return <Portrait key={name} name={name} right={slot === 1} active={!stage.active || name === stage.active}
        expression={stage.solemn ? 'worried' : name === stage.active ? beat.mood : 'neutral'}
        style={{...box((slot ? .83 : .17) * 1280 - width / 2, 720 - limit, width, limit), overflow: 'hidden'}} />;
    })}
    <Pressable accessibilityLabel="Advance dialogue" onPress={advance} style={fill} />
    {phone ? <Phone archived={chapter === 8} lines={beats.slice(chatStart, index + 1)} advance={advance} /> :
      <View pointerEvents="box-none" style={{position: 'absolute', bottom, height,
        left: speaking ? bubbleLeft : paper ? 140 : 0, width: speaking ? bubbleWidth : paper ? 1000 : 1280}}>
        {speaking ? <Bubble width={bubbleWidth} height={height}
          tail={Math.min(bubbleWidth - 30, Math.max(30, face * 1280 - bubbleLeft))} />
          : <View pointerEvents="none" style={[fill, {backgroundColor: paper ? '#f3eee5fa' : '#18242bcf', borderRadius: paper ? 12 : 0}]} />}
        <View pointerEvents="box-none" style={{flex: 1, paddingHorizontal: speaking ? 40 : paper ? 32 : 112, paddingVertical: 16}}>
          <Pressable onPress={advance}><Label size={20} color={paper ? '#365e65' : C.sea}>{title}</Label></Pressable>
          <ScrollView key={index} keyboardShouldPersistTaps="handled" style={{flex: 1, marginTop: 6}}>
            <Pressable onPress={advance}><Label size={speaking ? 25 : 19} color={paper ? C.ink : C.paper}
              style={{lineHeight: speaking ? 32 : 25}}>{reveal ? text : line.slice(0, count).join('')}</Label></Pressable>
            {reveal && !choice && options.map(option =>
              <Button key={option.label} style={{alignItems: 'flex-start', marginTop: 7}}
                onPress={savingChoice ? null : () => choose(option)}>{option.label}</Button>)}
            {choiceError && <Label color={C.coral} size={16}>Couldn’t save your choice. Tap an option to try again.</Label>}
            {choice && <View style={{paddingTop: 10}}>
              <Label color={C.sea}>Your choice: {choice.label}</Label><Label>{choice.response}</Label>
            </View>}
          </ScrollView>
          {(!reveal || !options.length || choice) && <Pressable onPress={advance} style={{alignSelf: 'flex-end'}}>
            <Label color={paper ? '#365e65' : C.sea} size={13}>{reveal ? 'Tap to continue' : 'Tap to reveal'}</Label></Pressable>}
        </View>
      </View>}
    <Button style={box(1215, 12, 45, 47)} onPress={() => setMenu('options')}>•••</Button>
    {menu && <Overlay title={menu === 'options' ? 'Story options' : 'Story journal'} close={() => setMenu(null)}>
      {menu === 'options' ? <>
        <Button onPress={() => setMenu('journal')}>Story journal</Button>
        <Button onPress={() => { setInstant(!instant); setMenu(null); }}>{instant ? 'Enable typewriter' : 'Show text instantly'}</Button>
        <Button onPress={() => { setMenu(null); settings(); }}>Settings</Button>
      </> : beats.slice(0, index + 1).map((item, i) =>
        <Label key={i}>{item.chatSender ?? names[item.who] ?? 'DAVSU'} · {(variant ? item.jodi : item.gabo) ?? item.text}</Label>)}
    </Overlay>}
  </View>;
}

function Bubble({ width, height, tail }) {
  const color = '#333639d6';
  return <View pointerEvents="none" style={fill}>
    {[{top: 0, height: 6, inset: 18}, {top: 6, height: 12, inset: 6},
      {top: 18, height: height - 36, inset: 0}, {top: height - 18, height: 12, inset: 6},
      {top: height - 6, height: 6, inset: 18}].map(({top, height: h, inset}) =>
      <View key={top} style={[box(inset, top, width - 2 * inset, h), {backgroundColor: color}]} />)}
    {[6, 14, 24].map((w, i) => <View key={w} style={[box(tail - w / 2, -21 + i * 7, w, 7), {backgroundColor: color}]} />)}
  </View>;
}

function Phone({ lines, archived, advance }) {
  const last = lines.at(-1);
  const messages = useRef(null);
  return <View pointerEvents="box-none" style={[fill, {alignItems: 'center', backgroundColor: '#15212488'}]}>
    <View style={{marginTop: 17, width: 430, height: 686, borderRadius: 38, borderWidth: 12,
      borderColor: '#141c20', backgroundColor: '#e3e7dc', overflow: 'hidden'}}>
      <View style={{padding: 17, backgroundColor: '#263c3c'}}>
        <Label size={13}>{archived ? '4:38' : last.chatTime}</Label>
        <Label size={21}>The four of us</Label>
      </View>
      <Label style={{textAlign: 'center', paddingVertical: 8}} color="#485552" size={14}>
        {archived ? 'First year · lunch break' : 'Today · jeepney stop'}
      </Label>
      <ScrollView ref={messages} onContentSizeChange={() => messages.current?.scrollToEnd({animated: false})}
        style={{flex: 1}} contentContainerStyle={{paddingHorizontal: 13, gap: 7}}>
        {lines.map((item, i) => <Pressable key={i} onPress={advance}
          style={{alignSelf: item.chatSender === 'Miguel' ? 'flex-end' : 'flex-start', width: '88%', padding: 9,
            borderRadius: 13, backgroundColor: item.chatSender === 'Miguel' ? '#afd0c1' : '#f3eee5'}}>
          <Label color="#405751" size={14}>{item.chatSender} · {item.chatTime}</Label>
          {item.chatPhoto && <Image source={cards.friends_photo} style={{width: 230, height: 125, marginVertical: 6}} resizeMode="contain" />}
          <Label color={C.ink} size={21}>{item.text}</Label>
        </Pressable>)}
      </ScrollView>
      <Button onPress={advance} style={{margin: 8, backgroundColor: '#365e65'}}>Tap to continue</Button>
    </View>
  </View>;
}
