import React, { useEffect, useEffectEvent } from 'react';
import { BackHandler, Image, Platform, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Asset } from 'expo-asset';
import { backgrounds, portraits } from './assets';
import { fitPortrait } from './portraitGeometry';

export const C = {
  ink: '#18242b', paper: '#f3eee5', sea: '#a4c9c5', rule: '#536267',
  glass: '#18242b99', teal: '#365e65b0', coral: '#e6a4a1', editor: '#131e23',
};
export const fill = StyleSheet.absoluteFillObject;
export const box = (left, top, width, height) => ({ position: 'absolute', left, top, width, height });

export function Label({ children, size = 18, color = C.paper, style }) {
  return <Text allowFontScaling={false} style={[{fontFamily: 'Silkscreen', fontSize: size, color}, style]}>{children}</Text>;
}
export function Button({ children, onPress, active, style, size = 16, plain }) {
  return <Pressable accessibilityRole="button" disabled={!onPress} onPress={onPress}
    style={({pressed}) => [styles.button, plain && styles.plain,
      (active || pressed) && styles.selected, !onPress && {opacity: .48}, style]}>
    <Label size={size}>{children}</Label>
  </Pressable>;
}
export function Art({ source, name, style, contain = false }) {
  const image = source ?? backgrounds[name];
  return image ? <Image source={image} resizeMode={contain ? 'contain' : 'cover'}
    style={[fill, {width: '100%', height: '100%'}, style]} fadeDuration={0} /> : null;
}
export function Portrait({ name, expression = 'neutral', right, active = true, style }) {
  const options = portraits[name];
  const source = options?.[`${expression}_left`] ?? options?.neutral_left;
  if (!source) return null;
  const {width, height} = Platform.OS === 'web'
    ? Asset.fromModule(source)
    : Image.resolveAssetSource(source);
  const frame = StyleSheet.flatten(style);
  const bounds = fitPortrait(frame, {width, height});
  const imageStyle = {
    position: 'absolute', bottom: 0, ...bounds,
    transform: [{scaleX: right ? 1 : -1}],
  };
  return <View style={style}>
    <Image source={source} fadeDuration={0} resizeMode="contain"
      style={imageStyle} />
    {!active && <Image source={source} fadeDuration={0} resizeMode="contain"
      style={[imageStyle, {tintColor: '#000', opacity: .14}]} />}
  </View>;
}
export function Overlay({ title, close, children, compact = false }) {
  const closeFromBack = useEffectEvent(close);
  useEffect(() => {
    if (Platform.OS !== 'android') return;
    const back = BackHandler.addEventListener('hardwareBackPress', () => {
      closeFromBack();
      return true;
    });
    return () => back.remove();
  }, []);
  useEffect(() => {
    if (!compact || Platform.OS !== 'web') return;
    function onKeyDown(event) {
      if (event.key === 'Escape') closeFromBack();
    }
    document.addEventListener('keydown', onKeyDown);
    return () => document.removeEventListener('keydown', onKeyDown);
  }, [compact]);
  return <View style={[fill, styles.scrim, compact && styles.compactScrim]}>
    {compact && <Pressable style={fill} onPress={close} accessible={false} focusable={false} />}
    <View style={compact ? styles.compactModal : styles.modal} accessibilityViewIsModal>
      {!compact && <View style={styles.modalTitle}>
        <Label size={22} color={C.sea}>{title}</Label>
        <Button onPress={close}>Close</Button>
      </View>}
      <ScrollView keyboardShouldPersistTaps="handled"
        contentContainerStyle={compact ? styles.compactContent : styles.modalContent}>
        {children}
      </ScrollView>
    </View>
  </View>;
}
export const styles = StyleSheet.create({
  button: {paddingHorizontal: 18, paddingVertical: 10, minHeight: 41, alignItems: 'center',
    justifyContent: 'center', backgroundColor: C.glass, borderRadius: 7, borderWidth: 1, borderColor: '#8fb7b444'},
  plain: {backgroundColor: 'transparent', borderColor: 'transparent', alignItems: 'flex-start'},
  selected: {backgroundColor: C.teal, borderColor: C.sea},
  row: {flexDirection: 'row', alignItems: 'center', gap: 10},
  section: {backgroundColor: '#18242be8', padding: 18, gap: 12},
  scrim: {backgroundColor: '#0f171bc5', alignItems: 'center', justifyContent: 'center', zIndex: 8},
  modal: {width: '76%', maxHeight: '89%', backgroundColor: C.ink, borderRadius: 12,
    borderWidth: 1, borderColor: C.rule, padding: 22},
  modalTitle: {flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginBottom: 14},
  modalContent: {gap: 13, paddingBottom: 10},
  compactScrim: {paddingHorizontal: 40, backgroundColor: '#0000008a'},
  compactModal: {width: '100%', maxWidth: 490, maxHeight: '90%', borderRadius: 12,
    backgroundColor: C.ink, overflow: 'hidden'},
  compactContent: {padding: 24},
});
