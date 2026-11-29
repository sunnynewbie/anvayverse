/**
 * Automated Data Sync & Footprint Reduction Script
 * 
 * Validates scrapper/data (source of truth) and synchronizes only the active 
 * runtime packs and taxonomy into application/data/, strictly excluding 
 * backend CSV backups and review queues, and minifying all JSON payloads.
 */

const fs = require('fs');
const path = require('path');

const rootDir = path.resolve(__dirname, '..');
const scrapperDataDir = path.join(rootDir, 'scrapper', 'data');
const appDataDir = path.join(rootDir, 'application', 'data');

console.log('================================================================');
console.log('  ANVAY Mobile Local Data Sync & Reduction Pipeline');
console.log('================================================================');
console.log(`Source (Master):      ${scrapperDataDir}`);
console.log(`Target (Application): ${appDataDir}`);

// 1. Validation: ensure master source exists
if (!fs.existsSync(scrapperDataDir)) {
  console.error('ERROR: scrapper/data does not exist!');
  process.exit(1);
}

const requiredDirs = ['taxonomy', 'exports/packs'];
for (const rel of requiredDirs) {
  const full = path.join(scrapperDataDir, rel);
  if (!fs.existsSync(full)) {
    console.error(`ERROR: Missing required source folder: ${full}`);
    process.exit(1);
  }
}

// 2. Remove extraneous non-client directories from application/data
const bannedDirs = ['csv', 'review', 'raw', 'seed'];
bannedDirs.forEach(dir => {
  const target = path.join(appDataDir, dir);
  if (fs.existsSync(target)) {
    fs.rmSync(target, { recursive: true, force: true });
    console.log(`  Purged extraneous directory: application/data/${dir}`);
  }
});

// Helper: copy directory recursively
function copyDirSync(src, dest) {
  if (!fs.existsSync(dest)) {
    fs.mkdirSync(dest, { recursive: true });
  }
  const entries = fs.readdirSync(src, { withFileTypes: true });
  for (const entry of entries) {
    const srcPath = path.join(src, entry.name);
    const destPath = path.join(dest, entry.name);
    if (entry.isDirectory()) {
      copyDirSync(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

// 3. Sync taxonomy & exports/packs
console.log('\n[1/3] Syncing active runtime data from scrapper/data...');
copyDirSync(path.join(scrapperDataDir, 'taxonomy'), path.join(appDataDir, 'taxonomy'));
console.log('  ✓ Synced taxonomy/');
copyDirSync(path.join(scrapperDataDir, 'exports', 'packs'), path.join(appDataDir, 'exports', 'packs'));
console.log('  ✓ Synced exports/packs/');

// 4. Minify all JSON files in application/data
console.log('\n[2/3] Minifying JSON payloads & stripping BOM...');
let beforeBytes = 0;
let afterBytes = 0;
let minifiedCount = 0;

function minifyFolder(dir) {
  const items = fs.readdirSync(dir, { withFileTypes: true });
  for (const item of items) {
    const fullPath = path.join(dir, item.name);
    if (item.isDirectory()) {
      minifyFolder(fullPath);
    } else if (item.name.endsWith('.json')) {
      const raw = fs.readFileSync(fullPath, 'utf8').replace(/^\uFEFF/, '');
      beforeBytes += Buffer.byteLength(raw, 'utf8');
      const parsed = JSON.parse(raw);
      const min = JSON.stringify(parsed);
      fs.writeFileSync(fullPath, min, 'utf8');
      afterBytes += Buffer.byteLength(min, 'utf8');
      minifiedCount++;
    }
  }
}

minifyFolder(appDataDir);
console.log(`  ✓ Minified ${minifiedCount} JSON files.`);
console.log(`  ✓ Unminified JSON size: ${(beforeBytes / 1024).toFixed(1)} KB`);
console.log(`  ✓ Minified JSON size:   ${(afterBytes / 1024).toFixed(1)} KB`);
console.log(`  ✓ Whitespace reduction: ${(((beforeBytes - afterBytes) / beforeBytes) * 100).toFixed(1)}%`);

// 5. Verification & Data Integrity Audit
console.log('\n[3/3] Verifying Data Integrity...');
const packsDir = path.join(appDataDir, 'exports', 'packs');
const taxonomyDir = path.join(appDataDir, 'taxonomy');

let totalWorks = 0;
fs.readdirSync(packsDir).filter(f => f.endsWith('.json')).forEach(f => {
  const content = JSON.parse(fs.readFileSync(path.join(packsDir, f), 'utf8'));
  const works = content.works || [];
  totalWorks += works.length;
});

const deities = JSON.parse(fs.readFileSync(path.join(taxonomyDir, 'deities.json'), 'utf8'));
const forms = JSON.parse(fs.readFileSync(path.join(taxonomyDir, 'forms.json'), 'utf8'));
const occasions = JSON.parse(fs.readFileSync(path.join(taxonomyDir, 'occasions.json'), 'utf8'));

console.log(`  ✓ Total Works across packs:  ${totalWorks}`);
console.log(`  ✓ Total Deities in taxonomy: ${Array.isArray(deities) ? deities.length : Object.keys(deities).length}`);
console.log(`  ✓ Total Forms in taxonomy:   ${Array.isArray(forms) ? forms.length : Object.keys(forms).length}`);
console.log(`  ✓ Total Occasions:           ${Array.isArray(occasions) ? occasions.length : Object.keys(occasions).length}`);

// Final footprint calculation
let finalTotalBytes = 0;
function calcTotal(dir) {
  const items = fs.readdirSync(dir, { withFileTypes: true });
  for (const item of items) {
    const full = path.join(dir, item.name);
    if (item.isDirectory()) calcTotal(full);
    else finalTotalBytes += fs.statSync(full).size;
  }
}
calcTotal(appDataDir);

console.log('================================================================');
console.log(`SUCCESS: application/data is verified and optimized!`);
console.log(`Final application/data footprint: ${(finalTotalBytes / 1024).toFixed(1)} KB (${(finalTotalBytes / (1024 * 1024)).toFixed(2)} MB)`);
console.log('================================================================');
