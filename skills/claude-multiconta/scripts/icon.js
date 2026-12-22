// osascript -l JavaScript icon.js <Claude.app> <#hex> <out.png>
// Recolors the icon of the Claude app installed on this Mac. The repository ships no logo.
ObjC.import('AppKit'); ObjC.import('CoreImage');
function run(a) {
  const [app, hex, out] = a, N = 1024;
  const t = [1, 3, 5].map(i => parseInt(hex.substr(i, 2), 16) / 255);
  const icon = $.NSWorkspace.sharedWorkspace.iconForFile(app);
  icon.setSize($.NSMakeSize(N, N));
  const src = $.CIImage.imageWithData(icon.TIFFRepresentation);
  const f = $.CIFilter.filterWithName('CIColorMatrix');
  // Uses the green/blue channels of the orange: white stays white, the background becomes the target color.
  const g = 0.40, v = i => $.CIVector.vectorWithXYZW(0, (1 - t[i]) / (1 - g) / 2, (1 - t[i]) / (1 - g) / 2, 0);
  const b = t.map(x => 1 - (1 - x) / (1 - g));
  f.setValueForKey(src, 'inputImage');
  f.setValueForKey(v(0), 'inputRVector'); f.setValueForKey(v(1), 'inputGVector'); f.setValueForKey(v(2), 'inputBVector');
  f.setValueForKey($.CIVector.vectorWithXYZW(b[0], b[1], b[2], 0), 'inputBiasVector');
  // CPU rendering: the GPU path can hang on Macs without one, such as virtual machines.
  const opts = $.NSMutableDictionary.dictionary;
  opts.setObjectForKey($.NSNull.null, 'working_color_space'); opts.setObjectForKey($.NSNumber.numberWithBool(true), 'software_renderer');
  const ctx = $.CIContext.contextWithOptions(opts);
  const img = f.valueForKey('outputImage');
  const cg = ctx.createCGImageFromRect(img, img.extent);
  const rep = $.NSBitmapImageRep.alloc.initWithCGImage(cg);
  if (!rep.representationUsingTypeProperties(4, $()).writeToFileAtomically(out, true)) throw new Error('icon not written');
}
