import React from 'react';
import { View } from 'react-native';

export default function VolumeSlider({ label, value, onChange }) {
  return <View style={{height: 48, justifyContent: 'center', paddingHorizontal: 14}}>
    <input className="qb-volume" type="range" aria-label={label}
      min={0} max={100} step={1} value={Math.round(value * 100)}
      onChange={event => onChange(Number(event.currentTarget.value) / 100)}
      style={{'--volume': `${value * 100}%`}} />
  </View>;
}

export function VolumeSliderStyles() {
  return <style>{`
    .qb-volume {
      appearance: none;
      width: 100%;
      height: 24px;
      margin: 0;
      background: transparent;
      cursor: pointer;
    }
    .qb-volume::-webkit-slider-runnable-track {
      height: 4px;
      border-radius: 4px;
      background: linear-gradient(to right, #a4c9c5 var(--volume), #36444b var(--volume));
    }
    .qb-volume::-webkit-slider-thumb {
      appearance: none;
      width: 20px;
      height: 20px;
      border: 0;
      border-radius: 50%;
      background: #a4c9c5;
      margin-top: -8px;
    }
    .qb-volume::-moz-range-track {
      height: 4px;
      border-radius: 4px;
      background: #36444b;
    }
    .qb-volume::-moz-range-progress {
      height: 4px;
      border-radius: 4px;
      background: #a4c9c5;
    }
    .qb-volume::-moz-range-thumb {
      width: 20px;
      height: 20px;
      border: 0;
      border-radius: 50%;
      background: #a4c9c5;
    }
  `}</style>;
}
