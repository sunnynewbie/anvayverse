const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { execSync } = require('child_process');

// Determine root directory (handles being run from root, scripts, or application)
let rootDir = process.cwd();
if (!fs.existsSync(path.join(rootDir, 'vercel.json'))) {
  if (fs.existsSync(path.join(rootDir, '..', 'vercel.json'))) {
    rootDir = path.resolve(rootDir, '..');
  } else if (fs.existsSync(path.join(rootDir, '..', '..', 'vercel.json'))) {
    rootDir = path.resolve(rootDir, '..', '..');
  }
}

const versionFilePath = path.join(rootDir, 'version.json');
const deploymentsFilePath = path.join(rootDir, 'deployments.json');
const archiveDir = path.join(rootDir, 'archive', 'apks');
const appDir = path.join(rootDir, 'application');
const pubspecPath = path.join(appDir, 'pubspec.yaml');
const vercelJsonPath = path.join(rootDir, 'vercel.json');
const indexHtmlPath = path.join(rootDir, 'public', 'index.html');
const appJsPath = path.join(rootDir, 'public', 'js', 'app.js');
const downloadsDir = path.join(rootDir, 'public', 'downloads');

function readJson(filePath, defaultValue = null) {
  if (!fs.existsSync(filePath)) return defaultValue;
  try {
    const raw = fs.readFileSync(filePath, 'utf8').replace(/^\uFEFF/, '');
    return JSON.parse(raw);
  } catch (_) {
    return defaultValue;
  }
}

// CLI Arguments
const args = process.argv.slice(2);

// Check if user requested --history
if (args.includes('--history') || args.includes('-h') || args.includes('history')) {
  console.log('========================================================================================');
  console.log('  BhaktiVani APK Deployment History');
  console.log('========================================================================================');
  
  const data = readJson(deploymentsFilePath, { deployments: [] });
  const list = (data && data.deployments) || [];
  if (list.length === 0) {
    console.log('No deployments recorded yet.');
    process.exit(0);
  }

  console.table(
    list.map((d, index) => ({
      '#': index + 1,
      Version: `v${d.version}`,
      Build: d.buildNumber,
      'Deployed At': new Date(d.deployedAt).toLocaleString(),
      'APK File': d.apkFileName,
      Size: `${d.apkSizeMb} MB`,
      'SHA-256': d.sha256 ? `${d.sha256.substring(0, 12)}...` : 'N/A',
      Archived: fs.existsSync(path.join(rootDir, d.archivePath || '')) ? '✓ Yes' : 'No',
    }))
  );
  console.log(`\nArchived APKs location: ${archiveDir}`);
  process.exit(0);
}

console.log('=====================================================');
console.log('  BhaktiVani Automated Release & Deploy Pipeline');
console.log('=====================================================');
console.log(`Root Directory: ${rootDir}`);

// 1. Version Management
let versionData = readJson(versionFilePath, {
  version: '0.1',
  buildNumber: 1,
  isFirstDeployment: true,
});

// Parse CLI flags (e.g. --version 0.2 or 0.2)
let targetVersion = null;
for (let i = 0; i < args.length; i++) {
  if (args[i] === '--version' || args[i] === '-v') {
    targetVersion = args[i + 1];
    i++;
  } else if (!args[i].startsWith('-') && /^\d+(\.\d+)+$/.test(args[i])) {
    targetVersion = args[i];
  }
}

let nextVersion;
let nextBuildNumber;

if (targetVersion) {
  nextVersion = targetVersion;
  nextBuildNumber = (versionData.buildNumber || 1) + 1;
} else if (versionData.isFirstDeployment) {
  nextVersion = versionData.version || '0.1';
  nextBuildNumber = versionData.buildNumber || 1;
} else {
  // Increment minor/patch version (e.g., 0.1 -> 0.2, or 0.1.0 -> 0.1.1)
  const parts = (versionData.version || '0.1').split('.').map(n => parseInt(n, 10));
  if (parts.length >= 2) {
    parts[parts.length - 1] += 1;
    nextVersion = parts.join('.');
  } else {
    nextVersion = '0.2';
  }
  nextBuildNumber = (versionData.buildNumber || 1) + 1;
}

console.log(`\n[1/4] Version Config:`);
console.log(`  App Version:  v${nextVersion}`);
console.log(`  Build Number: ${nextBuildNumber}`);

// Update pubspec.yaml
const semver3Parts = nextVersion.split('.').length === 2 ? `${nextVersion}.0` : nextVersion;
let pubspec = fs.readFileSync(pubspecPath, 'utf8');
pubspec = pubspec.replace(/^version:\s*.*$/m, `version: ${semver3Parts}+${nextBuildNumber}`);
fs.writeFileSync(pubspecPath, pubspec, 'utf8');
console.log(`  Updated pubspec.yaml -> version: ${semver3Parts}+${nextBuildNumber}`);

// 2. Build Release APK
console.log(`\n[2/4] Building Release APK with Flutter...`);
const buildCmd = 'flutter build apk --release';
console.log(`  Running: "${buildCmd}" in ${appDir}`);
try {
  execSync(buildCmd, { cwd: appDir, stdio: 'inherit' });
} catch (err) {
  console.error('\nERROR: Flutter APK build failed!');
  process.exit(1);
}

const builtApkPath = path.join(appDir, 'build', 'app', 'outputs', 'flutter-apk', 'app-release.apk');
if (!fs.existsSync(builtApkPath)) {
  console.error(`\nERROR: Expected APK not found at: ${builtApkPath}`);
  process.exit(1);
}

const apkStats = fs.statSync(builtApkPath);
const sizeMb = (apkStats.size / (1024 * 1024)).toFixed(1);
const apkBuffer = fs.readFileSync(builtApkPath);
const sha256Hash = crypto.createHash('sha256').update(apkBuffer).digest('hex');

console.log(`  APK Built Successfully: ${sizeMb} MB (${apkStats.size} bytes)`);
console.log(`  APK SHA-256 Checksum:   ${sha256Hash}`);

// 3. Update Web Assets & Vercel Config & Archive
console.log(`\n[3/4] Updating Web Portal Assets, Archive, and Vercel Config...`);
if (!fs.existsSync(downloadsDir)) {
  fs.mkdirSync(downloadsDir, { recursive: true });
}
if (!fs.existsSync(archiveDir)) {
  fs.mkdirSync(archiveDir, { recursive: true });
}

// Clean old APKs from public/downloads (to prevent bloating Vercel upload)
const existingFiles = fs.readdirSync(downloadsDir);
for (const file of existingFiles) {
  if (file.endsWith('.apk')) {
    fs.unlinkSync(path.join(downloadsDir, file));
    console.log(`  Removed old APK from public/downloads: ${file}`);
  }
}

// Copy new APK to public/downloads
const targetApkName = `bhakti-vani-v${nextVersion}.apk`;
const destApkPath = path.join(downloadsDir, targetApkName);
fs.copyFileSync(builtApkPath, destApkPath);
console.log(`  Copied APK -> public/downloads/${targetApkName}`);

// Archive new APK into archive/apks/
const archiveApkPath = path.join(archiveDir, targetApkName);
fs.copyFileSync(builtApkPath, archiveApkPath);
console.log(`  Archived APK -> archive/apks/${targetApkName} (historical copy preserved)`);

// Also update bhajan-vaani.apk in outputs
const alternateApkPath = path.join(appDir, 'build', 'app', 'outputs', 'flutter-apk', 'bhajan-vaani.apk');
try {
  fs.copyFileSync(builtApkPath, alternateApkPath);
} catch (_) {}

// Update vercel.json
let vercelJson = fs.readFileSync(vercelJsonPath, 'utf8');
vercelJson = vercelJson.replace(
  /filename=\\"bhakti-vani-v.*?\.apk\\"/g,
  `filename=\\"${targetApkName}\\"`
);
fs.writeFileSync(vercelJsonPath, vercelJson, 'utf8');
console.log(`  Updated vercel.json download filename -> ${targetApkName}`);

// Update public/index.html
let indexHtml = fs.readFileSync(indexHtmlPath, 'utf8');
indexHtml = indexHtml.replace(/\/downloads\/bhakti-vani-v.*?\.apk/g, `/downloads/${targetApkName}`);
indexHtml = indexHtml.replace(/download="bhakti-vani-v.*?\.apk"/g, `download="${targetApkName}"`);
indexHtml = indexHtml.replace(
  /<span data-i18n="btnDownloadApk">Download APK \(v.*?\)<\/span>/g,
  `<span data-i18n="btnDownloadApk">Download APK (v${nextVersion})</span>`
);
indexHtml = indexHtml.replace(
  /<span>Android Version .*? \(Build .*?\)<\/span>/g,
  `<span>Android Version ${nextVersion} (Build ${nextBuildNumber})</span>`
);
indexHtml = indexHtml.replace(
  /<span data-i18n="btnDownloadApkCard">Download APK \(v.*? • .*? MB\)<\/span>/g,
  `<span data-i18n="btnDownloadApkCard">Download APK (v${nextVersion} • ${sizeMb} MB)</span>`
);
fs.writeFileSync(indexHtmlPath, indexHtml, 'utf8');
console.log(`  Updated public/index.html download links and version labels`);

// Update public/js/app.js
let appJs = fs.readFileSync(appJsPath, 'utf8');
appJs = appJs.replace(
  /btnDownloadApk:\s*'Download APK \(v.*?\)'/g,
  `btnDownloadApk: 'Download APK (v${nextVersion})'`
);
appJs = appJs.replace(
  /btnDownloadApkCard:\s*'Download APK \(v.*? • .*? MB\)'/g,
  `btnDownloadApkCard: 'Download APK (v${nextVersion} • ${sizeMb} MB)'`
);
appJs = appJs.replace(
  /filename:\s*'bhakti-vani-v.*?\.apk'/g,
  `filename: '${targetApkName}'`
);
appJs = appJs.replace(
  /version:\s*'[\d\.]+'/g,
  `version: '${nextVersion}'`
);
fs.writeFileSync(appJsPath, appJs, 'utf8');
console.log(`  Updated public/js/app.js translation dictionaries and analytics metadata`);

// Record in deployments.json history
let historyData = readJson(deploymentsFilePath, { deployments: [] });
const deploymentRecord = {
  version: nextVersion,
  buildNumber: nextBuildNumber,
  deployedAt: new Date().toISOString(),
  apkFileName: targetApkName,
  apkSizeBytes: apkStats.size,
  apkSizeMb: parseFloat(sizeMb),
  sha256: sha256Hash,
  archivePath: `archive/apks/${targetApkName}`,
  vercelProductionUrl: 'https://bhajanscapper.vercel.app',
};

historyData.deployments = historyData.deployments || [];
historyData.deployments.push(deploymentRecord);
fs.writeFileSync(deploymentsFilePath, JSON.stringify(historyData, null, 2), 'utf8');
console.log(`  Updated deployments.json (tracking entry #${historyData.deployments.length})`);

// Save updated version.json
const updatedVersionData = {
  version: nextVersion,
  buildNumber: nextBuildNumber,
  isFirstDeployment: false,
  lastDeployedAt: deploymentRecord.deployedAt,
  apkFileName: targetApkName,
  apkSizeMb: parseFloat(sizeMb),
  sha256: sha256Hash,
};
fs.writeFileSync(versionFilePath, JSON.stringify(updatedVersionData, null, 2), 'utf8');
console.log(`  Updated version.json`);

// 4. Deploy to Vercel
console.log(`\n[4/4] Deploying to Vercel Production...`);
try {
  execSync('vercel --prod --yes', { cwd: rootDir, stdio: 'inherit' });
  console.log('\n=====================================================');
  console.log('  SUCCESSFULLY DEPLOYED TO VERCEL!');
  console.log('=====================================================');
  console.log(`  App Version:     v${nextVersion} (Build ${nextBuildNumber})`);
  console.log(`  Live URL:        https://bhajanscapper.vercel.app`);
  console.log(`  APK Download:    https://bhajanscapper.vercel.app/downloads/${targetApkName}`);
  console.log(`  Archived Copy:   archive/apks/${targetApkName}`);
  console.log(`  SHA-256:         ${sha256Hash}`);
  console.log('=====================================================\n');
} catch (err) {
  console.error('\nERROR: Vercel deployment failed!');
  process.exit(1);
}
