import { blocking } from './blocking.js';

const cheerful = new Set(['archive_ledger', 'roster_lab', 'admin_queue', 'corridor_bench',
  'classroom_clipboard', 'plaza_photo', 'folder_handoff']);
const boundary = (beats, i) => beats[i].scene || beats[i].sceneArt ||
  beats[i].memory !== beats[i - 1].memory || beats[i].chatSender || beats[i - 1].chatSender ||
  beats[i].who === 'e' || beats[i - 1].who === 'e';

export function stageStory(beats, index, avatar, chapter, recap) {
  const beat = beats[index];
  const character = code => ({
    p: avatar === 'girl' ? 'jodi' : 'gabo', f: avatar === 'girl' ? 'gabo' : 'jodi',
    v: 'visitor', m: 'miguel_santos', l: 'ms_liza_reyes', h: 'eli',
    c: 'cara_dela_cruz', a: 'aling_nene',
  })[code];
  const active = character(beat.who);
  const paper = beat.who === 'e';
  const prior = beats.slice(0, index + 1).reverse();
  const fallback = chapter === 0 ? 'story_lab' : chapter <= 4 ? 'campus_day'
    : chapter <= 8 ? 'library_day' : chapter <= 12 ? 'corridor_day'
      : chapter <= 16 ? 'story_lab' : chapter < 20 ? 'rainy_courtyard' : 'memorial';
  const background = prior.find(line => line.scene)?.scene ?? fallback;
  const solemn = recap || (prior.find(line => line.solemn != null)?.solemn ?? beat.mood === 'worried');
  let art = paper ? 'eli_reflection' : beat.illustration;
  if (!art) {
    for (const line of prior) {
      if (line.memory !== beat.memory) break;
      if (line.sceneArt) { art = line.sceneArt; break; }
      if (line.scene) break;
    }
  }
  if (solemn && cheerful.has(art)) art = null;
  const fullScene = paper || !beat.illustration || beat.illustration === 'eli_library_shelf';
  const illustrated = fullScene && !beat.folderCloseUp ? blocking[art] ?? {} : {};
  let anchor = active ? index : null;
  if (anchor == null && !paper && !beat.chatSender) {
    for (let i = index; i > 0 && !boundary(beats, i); i--) {
      if (character(beats[i - 1].who)) { anchor = i - 1; break; }
    }
    for (let i = index + 1; anchor == null && i < beats.length && !boundary(beats, i); i++) {
      if (character(beats[i].who)) anchor = i;
    }
  }
  const speakers = [];
  let current = 0;
  if (anchor != null) {
    let first = anchor;
    while (first > 0 && !boundary(beats, first) && character(beats[first - 1].who)) first--;
    for (let i = first; i < beats.length; i++) {
      const speaker = character(beats[i].who);
      if (!speaker || (i > first && boundary(beats, i))) break;
      speakers.push(speaker);
      if (i === anchor) current = speakers.length;
    }
  }
  const slots = [null, null];
  const insert = !active && (beat.illustration || beat.sceneArt);
  if (speakers.length && (!art || (!insert && speakers.some(speaker => !illustrated[speaker])))) {
    art = null;
    const opening = [...new Set(speakers)].slice(0, 2);
    slots[0] = opening.find(s => s !== 'miguel_santos');
    slots[1] = opening.includes('miguel_santos') ? 'miguel_santos' : opening[1];
    let previous;
    for (const speaker of speakers.slice(0, current)) {
      if (!slots.includes(speaker)) {
        if (speaker === 'miguel_santos') {
          if (slots[1] === previous) slots[0] = previous;
          slots[1] = speaker;
        } else {
          const listening = 1 - slots.indexOf(previous);
          slots[listening === 0 || listening === 1 ? listening : 0] = speaker;
        }
      }
      previous = speaker;
    }
  }
  return { active, art, fullScene, illustrated, background, solemn, slots };
}

