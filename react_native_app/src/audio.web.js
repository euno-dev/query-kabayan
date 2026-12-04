import { Asset } from 'expo-asset';
import { audio } from './assets';

let music;
let current;
let active = true;
let levels = {music: .46, effects: .65, reducedMotion: false};

const audioUrl = source => Asset.fromModule(source).uri;
const start = player => player.play().catch(() => {});

export function audioSettings() { return levels; }

export function configureAudio(next) {
  levels = {...levels, ...next};
  if (music) music.volume = levels.music;
  return levels;
}

export function activateAudio(enabled) {
  active = enabled;
  if (!music) return;
  if (enabled) start(music);
  else music.pause();
}

export function playMusic(cue) {
  if (!audio[cue]) return;
  if (current !== cue) {
    music?.pause();
    music = new Audio(audioUrl(audio[cue]));
    music.loop = true;
    music.volume = levels.music;
    current = cue;
  }
  if (active && music.paused) start(music);
}

export function sound(cue = 'click') {
  if (!active) return;
  // A button press also unlocks background music after browser autoplay gating.
  if (music?.paused) start(music);
  if (!levels.effects || !audio[cue]) return;
  const player = new Audio(audioUrl(audio[cue]));
  player.volume = levels.effects * (cue === 'click' ? .55 : 1);
  start(player);
}
