// Bundles scene-renderer-entry.js (+ three.js + prop builders) into a single
// browser-loadable script, since the static HTML page can't resolve bare npm imports.
const path = require('path');
const esbuild = require('esbuild');

async function main() {
  await esbuild.build({
    entryPoints: [path.join(__dirname, 'scene-renderer-entry.js')],
    bundle: true,
    outfile: path.join(__dirname, 'scene-renderer.bundle.js'),
    platform: 'browser',
    format: 'iife',
    target: ['chrome110'],
    minify: false,
    define: { 'process.env.NODE_ENV': '"production"' },
  });
  console.log('[build-bundle] wrote scene-renderer.bundle.js');
}

main().catch((err) => {
  console.error('[build-bundle] failed:', err);
  process.exit(1);
});
