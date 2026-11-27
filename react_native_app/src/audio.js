import { createAudioPlayer, setAudioModeAsync } from 'expo-audio';
import { audio } from './assets';

let music;
let effects;
let current;
let active = true;
let levels = { music: .46, effects: .65, reducedMotion: false };
export function audioSettings() { return levels; }
export function configureAudio(next) {
  levels = {...levels, ...next};
  if (music) music.volume = levels.music;
  return levels;
}
export function activateAudio(enabled) {
  active = enabled;
  if (music) enabled ? music.play() : music.pause();
}
export function playMusic(cue) {
  if (!audio[cue] || current === cue) return;
  current = cue;
  if (!music) {
    setAudioModeAsync({playsInSilentMode: true}).catch(() => {});
    music = createAudioPlayer(audio[cue]);
  } else music.replace(audio[cue]);
  music.loop = true;
  music.volume = levels.music;
  if (active) music.play();
}
export function sound(cue = 'click') {
  if (!active || !levels.effects || !audio[cue]) return;
  if (!effects) effects = createAudioPlayer(audio[cue]);
  else effects.replace(audio[cue]);
  effects.volume = levels.effects * (cue === 'click' ? .55 : 1);
  effects.play();
}
