import React from 'react';
import Slider from '@react-native-community/slider';
import { C } from './ui';

export function VolumeSliderStyles() {
  return null;
}

export default function VolumeSlider({ label, value, onChange }) {
  return <Slider
    accessibilityLabel={label}
    value={value}
    onValueChange={onChange}
    minimumValue={0}
    maximumValue={1}
    step={0.01}
    minimumTrackTintColor={C.sea}
    maximumTrackTintColor='#36444b'
    thumbTintColor={C.sea}
    style={{height: 48}}
  />;
}
