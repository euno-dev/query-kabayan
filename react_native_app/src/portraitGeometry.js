// Fit both axes before anchoring. Waist-up art with a taller source crop
// otherwise overflows above the frame when sized by width alone.
export function fitPortrait(frame, image) {
  const scale = Math.min(frame.width / image.width, frame.height / image.height);
  const width = image.width * scale;
  return { width, height: image.height * scale, left: (frame.width - width) / 2 };
}
