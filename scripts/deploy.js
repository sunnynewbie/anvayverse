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
const gitRepoUrl = 'https://github.com/sunnynewbie/anvayverse';

function readJson(filePath, defaultValue = null) {
  if (!fs.existsSync(filePath)) return defaultValue;
  try {
    const raw = fs.readFileSync(filePath, 'utf8').replace(/^\uFEFF/, '');
    return JSON.parse(raw);
  } catch (_) {
    return defaultValue;
  }
}

// Parse CLI Arguments
const args = process.argv.slice(2);

// Check if user requested --history
if (args.includes('--history') || args.includes('-h') || args.includes('history')) {
  console.log('========================================================================================');
  console.log('  ANVAY APK Deployment & GitHub Releases History');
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
      Version: `v${d.version || 'N/A'}`,
      Build: d.buildNumber || 'N/A',
      Type: d.type || (d.apkFileName ? 'Mobile + Vercel' : 'Vercel Only'),
      'Deployed At': new Date(d.deployedAt).toLocaleString(),
      'APK File': d.apkFileName || '(none)',
      Size: d.apkSizeMb ? `${d.apkSizeMb} MB` : 'N/A',
      'GitHub Release': d.githubReleaseUrl ? '✓ Published' : 'N/A',
    }))
  );
  console.log(`\nGitHub Releases:    ${gitRepoUrl}/releases`);
  console.log(`Local APK Archive:  ${archiveDir}`);
  process.exit(0);
}

// Parse custom flags
const forceVercelOnly = args.includes('--vercel-only') || args.includes('--server-only') || args.includes('--backend-only');
const forceAppBuild = args.includes('--app') || args.includes('--mobile') || args.includes('--force-apk');
const isDryRun = args.includes('--dry-run');

let targetVersion = null;
let customNotes = null;

for (let i = 0; i < args.length; i++) {
  if (args[i] === '--version' || args[i] === '-v') {
    targetVersion = args[i + 1];
    i++;
  } else if (args[i] === '--notes' || args[i] === '--changelog' || args[i] === '-m') {
    customNotes = args[i + 1];
    i++;
  } else if (!args[i].startsWith('-') && /^\d+(\.\d+)+$/.test(args[i])) {
    targetVersion = args[i];
  }
}

console.log('================================================================');
console.log('  ANVAY Automated Release Pipeline (Smart CI/CD)');
console.log('================================================================');
console.log(`Root Directory: ${rootDir}`);

// Read current version state
const versionData = readJson(versionFilePath, {
  version: '0.1',
  buildNumber: 1,
  isFirstDeployment: false,
});
const currentVersion = versionData.version || '0.1';
const currentTag = `v${currentVersion}`;

// Helper: check if frontend/application has changes
function detectApplicationChanges(tag) {
  try {
    // 1. Uncommitted working-tree changes in application/
    const uncommitted = execSync('git status --porcelain application/', { cwd: rootDir, encoding: 'utf8' }).trim();
    if (uncommitted.length > 0) {
      return { hasChanges: true, reason: 'Uncommitted changes in application/' };
    }

    // 2. Check if tag exists in repo
    let tagExists = false;
    try {
      execSync(`git rev-parse --verify ${tag}`, { cwd: rootDir, stdio: 'pipe' });
      tagExists = true;
    } catch (_) {}

    // 3. Diff against tag or last commit
    let diffCmd = tagExists
      ? `git diff --name-only ${tag}..HEAD application/`
      : 'git diff --name-only HEAD~1 application/';

    const diff = execSync(diffCmd, { cwd: rootDir, encoding: 'utf8' }).trim();
    if (diff.length > 0) {
      const fileCount = diff.split('\n').filter(Boolean).length;
      return { hasChanges: true, reason: `${fileCount} file(s) changed in application/ since ${tagExists ? tag : 'HEAD~1'}` };
    }

    return { hasChanges: false, reason: `No changes in application/ since ${tagExists ? tag : 'HEAD~1'}` };
  } catch (err) {
    return { hasChanges: false, reason: `Git diff check skipped (${err.message})` };
  }
}

// Helper: extract commit messages for changelog
function getApplicationChangelog(tag) {
  if (customNotes) {
    return customNotes;
  }
  try {
    let tagExists = false;
    try {
      execSync(`git rev-parse --verify ${tag}`, { cwd: rootDir, stdio: 'pipe' });
      tagExists = true;
    } catch (_) {}

    let logCmd = tagExists
      ? `git log ${tag}..HEAD --oneline application/`
      : 'git log -n 5 --oneline application/';

    const log = execSync(logCmd, { cwd: rootDir, encoding: 'utf8' }).trim();
    if (!log) {
      return 'Maintenance, performance updates, and devotional content enrichments.';
    }
    return log.split('\n').map(line => `- ${line}`).join('\n');
  } catch (_) {
    return 'Maintenance, performance updates, and devotional content enrichments.';
  }
}

// Decide deployment mode
let shouldBuildApk = false;
let changeReason = '';

if (forceVercelOnly) {
  shouldBuildApk = false;
  changeReason = 'Explicitly requested Vercel-only deploy (--vercel-only)';
} else if (forceAppBuild || targetVersion) {
  shouldBuildApk = true;
  changeReason = targetVersion
    ? `Target version v${targetVersion} explicitly specified`
    : 'Mobile APK build explicitly requested (--app / --mobile)';
} else {
  // Auto-detection
  const detection = detectApplicationChanges(currentTag);
  shouldBuildApk = detection.hasChanges;
  changeReason = detection.reason;
}

console.log(`\nDeployment Mode Evaluation:`);
console.log(`  Target Mobile Version: v${currentVersion}`);
console.log(`  Frontend Status:       ${changeReason}`);
console.log(`  Build Mobile APK:      ${shouldBuildApk ? 'YES (Mobile changes present)' : 'NO (Backend/Server only)'}`);

// ============================================================================
// MODE A: BACKEND / VERCEL ONLY (NO FRONTEND CHANGES)
// ============================================================================
if (!shouldBuildApk) {
  console.log(`\n----------------------------------------------------------------`);
  console.log(`  Deploying Backend/API & Web Portal to Vercel Only`);
  console.log(`  (Preserving existing Mobile Release: v${currentVersion})`);
  console.log(`----------------------------------------------------------------`);

  if (isDryRun) {
    console.log(`\n[DRY-RUN] Would execute: vercel --prod --yes`);
    console.log(`[DRY-RUN] No APK build, no version bump, no GitHub Release.`);
    process.exit(0);
  }

  // Push to Git remote if there are commits
  try {
    const currentBranch = execSync('git branch --show-current', { cwd: rootDir, encoding: 'utf8' }).trim() || 'main';
    console.log(`\n[1/2] Syncing branch '${currentBranch}' with remote origin...`);
    execSync(`git push origin ${currentBranch}`, { cwd: rootDir, stdio: 'inherit' });
  } catch (err) {
    console.warn(`  Warning: Git push skipped or up-to-date (${err.message})`);
  }

  // Deploy to Vercel
  console.log(`\n[2/2] Deploying to Vercel Production...`);
  try {
    execSync('vercel --prod --yes', { cwd: rootDir, stdio: 'inherit' });
  } catch (err) {
    console.error(`\nERROR: Vercel deployment failed! Ensure 'vercel' CLI is logged in.`);
    process.exit(1);
  }

  // Record deployment in deployments.json
  const historyData = readJson(deploymentsFilePath, { deployments: [] });
  historyData.deployments = historyData.deployments || [];
  historyData.deployments.push({
    version: currentVersion,
    type: 'Vercel API & Portal (Backend Only)',
    deployedAt: new Date().toISOString(),
    notes: 'Backend/API and web portal update. Mobile app APK unchanged.',
    vercelProductionUrl: 'https://bhajanscapper.vercel.app',
  });
  fs.writeFileSync(deploymentsFilePath, JSON.stringify(historyData, null, 2), 'utf8');

  console.log('\n================================================================');
  console.log('  BACKEND & VERCEL DEPLOYMENT COMPLETE!');
  console.log('================================================================');
  console.log(`  Live URL:              https://bhajanscapper.vercel.app`);
  console.log(`  Active Mobile Release: v${currentVersion} (Unchanged, no unnecessary APK rebuild)`);
  console.log('================================================================\n');
  process.exit(0);
}

// ============================================================================
// MODE B: FULL MOBILE APK BUILD & GITHUB RELEASE + VERCEL DEPLOY
// ============================================================================
console.log(`\n----------------------------------------------------------------`);
console.log(`  Starting Full Mobile Release (Flutter APK + GitHub + Vercel)`);
console.log(`----------------------------------------------------------------`);

// 1. Calculate Version & Build Number
let nextVersion;
let nextBuildNumber;

if (targetVersion) {
  nextVersion = targetVersion;
  nextBuildNumber = (versionData.buildNumber || 1) + 1;
} else if (versionData.isFirstDeployment) {
  nextVersion = versionData.version || '0.1';
  nextBuildNumber = versionData.buildNumber || 1;
} else {
  const parts = (versionData.version || '0.1').split('.').map(n => parseInt(n, 10));
  if (parts.length >= 2) {
    parts[parts.length - 1] += 1;
    nextVersion = parts.join('.');
  } else {
    nextVersion = '0.2';
  }
  nextBuildNumber = (versionData.buildNumber || 1) + 1;
}

const changelog = getApplicationChangelog(currentTag);

console.log(`\n[1/5] Version & Changelog:`);
console.log(`  New Version:    v${nextVersion}`);
console.log(`  Build Number:   ${nextBuildNumber}`);
console.log(`  Changelog:\n${changelog}\n`);

if (isDryRun) {
  console.log(`[DRY-RUN] Would update pubspec.yaml to v${nextVersion}+${nextBuildNumber}`);
  console.log(`[DRY-RUN] Would run: flutter build apk --release`);
  console.log(`[DRY-RUN] Would create GitHub Release: v${nextVersion}`);
  console.log(`[DRY-RUN] Would deploy to Vercel.`);
  process.exit(0);
}

// Update pubspec.yaml
const semver3Parts = nextVersion.split('.').length === 2 ? `${nextVersion}.0` : nextVersion;
let pubspec = fs.readFileSync(pubspecPath, 'utf8');
pubspec = pubspec.replace(/^version:\s*.*$/m, `version: ${semver3Parts}+${nextBuildNumber}`);
fs.writeFileSync(pubspecPath, pubspec, 'utf8');
console.log(`  Updated pubspec.yaml -> version: ${semver3Parts}+${nextBuildNumber}`);

// 2. Build Release APKs (Split-per-ABI + Universal)
console.log(`\n[2/5] Building Release APKs with Flutter (Multi-APK Split-per-ABI + Universal)...`);

// First build split-per-ABI for small download size
const splitBuildCmd = 'flutter build apk --split-per-abi --android-skip-build-dependency-validation';
console.log(`  Running ABI Split: "${splitBuildCmd}" in ${appDir}`);
try {
  execSync(splitBuildCmd, { cwd: appDir, stdio: 'inherit' });
} catch (err) {
  console.error('\nERROR: Flutter ABI-split APK build failed!');
  process.exit(1);
}

// Next build universal release APK
const universalBuildCmd = 'flutter build apk --release --android-skip-build-dependency-validation';
console.log(`  Running Universal: "${universalBuildCmd}" in ${appDir}`);
try {
  execSync(universalBuildCmd, { cwd: appDir, stdio: 'inherit' });
} catch (err) {
  console.warn('  Warning: Universal APK build failed or skipped; continuing with ABI-split APKs.');
}

const flutterApkDir = path.join(appDir, 'build', 'app', 'outputs', 'flutter-apk');

const variantsConfig = [
  {
    arch: 'arm64',
    sourceFile: 'app-arm64-v8a-release.apk',
    targetSuffix: 'arm64-v8a',
    title: 'Modern Smartphones (64-bit ARM)',
    isDefault: true,
  },
  {
    arch: 'armv7',
    sourceFile: 'app-armeabi-v7a-release.apk',
    targetSuffix: 'armeabi-v7a',
    title: 'Older Phones (32-bit ARM)',
    isDefault: false,
  },
  {
    arch: 'x86_64',
    sourceFile: 'app-x86_64-release.apk',
    targetSuffix: 'x86_64',
    title: 'Emulators & PC (x86_64)',
    isDefault: false,
  },
  {
    arch: 'universal',
    sourceFile: 'app-release.apk',
    targetSuffix: 'universal',
    title: 'Universal All-in-One (All Devices)',
    isDefault: false,
  },
];

const builtVariants = [];
for (const v of variantsConfig) {
  const srcPath = path.join(flutterApkDir, v.sourceFile);
  if (fs.existsSync(srcPath)) {
    const stats = fs.statSync(srcPath);
    const sizeMb = (stats.size / (1024 * 1024)).toFixed(1);
    const buffer = fs.readFileSync(srcPath);
    const sha256 = crypto.createHash('sha256').update(buffer).digest('hex');
    const targetApkName = `anvay-v${nextVersion}-${v.targetSuffix}.apk`;
    builtVariants.push({
      ...v,
      srcPath,
      targetApkName,
      sizeBytes: stats.size,
      sizeMb: parseFloat(sizeMb),
      sha256,
    });
    console.log(`  ✓ Built ${v.targetSuffix}: ${sizeMb} MB (${stats.size} bytes) - SHA: ${sha256.substring(0, 16)}...`);
  }
}

if (builtVariants.length === 0) {
  console.error('\nERROR: Expected APKs not found in outputs directory!');
  process.exit(1);
}

const defaultVariant = builtVariants.find(v => v.isDefault) || builtVariants[0];
const targetApkName = `anvay-v${nextVersion}.apk`;
const sizeMb = defaultVariant.sizeMb;
const sha256Hash = defaultVariant.sha256;

// 3. Update Web Assets & Vercel Config & Archive
console.log(`\n[3/5] Updating Web Portal Assets, Archive, and Vercel Config...`);
if (!fs.existsSync(downloadsDir)) fs.mkdirSync(downloadsDir, { recursive: true });
if (!fs.existsSync(archiveDir)) fs.mkdirSync(archiveDir, { recursive: true });

// Clean old APKs from public/downloads
const existingFiles = fs.readdirSync(downloadsDir);
for (const file of existingFiles) {
  if (file.endsWith('.apk')) {
    fs.unlinkSync(path.join(downloadsDir, file));
    console.log(`  Removed old APK from public/downloads: ${file}`);
  }
}

// Copy all variants to archive and public/downloads
const archivedApkPaths = [];
for (const v of builtVariants) {
  const archiveApkPath = path.join(archiveDir, v.targetApkName);
  fs.copyFileSync(v.srcPath, archiveApkPath);
  archivedApkPaths.push(archiveApkPath);
  console.log(`  Archived APK -> archive/apks/${v.targetApkName}`);

  const destApkPath = path.join(downloadsDir, v.targetApkName);
  fs.copyFileSync(v.srcPath, destApkPath);
  console.log(`  Copied APK   -> public/downloads/${v.targetApkName}`);
}

// Also create default legacy alias (points to optimized ARM64 variant)
const defaultDestPath = path.join(downloadsDir, targetApkName);
fs.copyFileSync(defaultVariant.srcPath, defaultDestPath);
console.log(`  Created default alias -> public/downloads/${targetApkName} (${defaultVariant.sizeMb} MB)`);

// Update vercel.json download filename if present
let vercelJson = fs.readFileSync(vercelJsonPath, 'utf8');
vercelJson = vercelJson.replace(/filename=\\"anvay-v.*?\.apk\\"/g, `filename=\\"${defaultVariant.targetApkName}\\"`);
fs.writeFileSync(vercelJsonPath, vercelJson, 'utf8');
console.log(`  Updated vercel.json download headers`);

// Update public/index.html (preserve per-architecture links, update versions, sizes, and SHA-256)
let indexHtml = fs.readFileSync(indexHtmlPath, 'utf8');
for (const v of builtVariants) {
  const archHrefRegex = new RegExp(`/downloads/anvay-v[\\d\\.]+-${v.targetSuffix}\\.apk`, 'g');
  const archDlRegex = new RegExp(`download="anvay-v[\\d\\.]+-${v.targetSuffix}\\.apk"`, 'g');
  const archSizeRegex = new RegExp(`(<div id="apk-size-${v.arch}"[^>]*>).*?(<\\/div>)`, 'g');
  indexHtml = indexHtml.replace(archHrefRegex, `/downloads/${v.targetApkName}`);
  indexHtml = indexHtml.replace(archDlRegex, `download="${v.targetApkName}"`);
  indexHtml = indexHtml.replace(archSizeRegex, `$1${v.sizeMb} MB$2`);
}
indexHtml = indexHtml.replace(
  /<span data-i18n="btnDownloadApk">Download APK \(v.*?\)<\/span>/g,
  `<span data-i18n="btnDownloadApk">Download APK (v${nextVersion} • ${defaultVariant.sizeMb} MB)</span>`
);
indexHtml = indexHtml.replace(
  /<span>Android Version .*? \(Build .*?\)<\/span>/g,
  `<span>Android Version ${nextVersion} (Build ${nextBuildNumber})</span>`
);
indexHtml = indexHtml.replace(
  /<span data-i18n="btnDownloadApkCard">Download APK \(v.*? • .*? MB\)<\/span>/g,
  `<span data-i18n="btnDownloadApkCard">Download APK (v${nextVersion} • ${defaultVariant.sizeMb} MB)</span>`
);
indexHtml = indexHtml.replace(
  /(<span class="checksum-code" id="apk-sha256-code">).*?(<\/span>)/g,
  `$1${defaultVariant.sha256.toUpperCase()}$2`
);
fs.writeFileSync(indexHtmlPath, indexHtml, 'utf8');
console.log(`  Updated public/index.html download links, per-arch sizes, and SHA-256`);

// Update public/js/app.js
let appJs = fs.readFileSync(appJsPath, 'utf8');
appJs = appJs.replace(/btnDownloadApk:\s*'Download APK \(v.*?\)'/g, `btnDownloadApk: 'Download APK (v${nextVersion} • ${defaultVariant.sizeMb} MB)'`);
appJs = appJs.replace(/btnDownloadApkCard:\s*'Download APK \(v.*? • .*? MB\)'/g, `btnDownloadApkCard: 'Download APK (v${nextVersion} • ${defaultVariant.sizeMb} MB)'`);
appJs = appJs.replace(/filename:\s*'anvay-v.*?\.apk'/g, `filename: '${defaultVariant.targetApkName}'`);
appJs = appJs.replace(/version:\s*'[\d\.]+'/g, `version: '${nextVersion}'`);
fs.writeFileSync(appJsPath, appJs, 'utf8');
console.log(`  Updated public/js/app.js translation dictionaries`);

// 4. Record deployment & update version.json (before git commit so metadata is included)
let githubReleaseUrl = `${gitRepoUrl}/releases/tag/v${nextVersion}`;
let githubDownloadUrl = `${gitRepoUrl}/releases/download/v${nextVersion}/${defaultVariant.targetApkName}`;

const apksMetadata = {};
for (const v of builtVariants) {
  apksMetadata[v.arch] = {
    fileName: v.targetApkName,
    architecture: v.targetSuffix,
    title: v.title,
    sizeBytes: v.sizeBytes,
    sizeMb: v.sizeMb,
    sha256: v.sha256,
    githubUrl: `${gitRepoUrl}/releases/download/v${nextVersion}/${v.targetApkName}`,
    isRecommended: v.isDefault,
  };
}

let historyData = readJson(deploymentsFilePath, { deployments: [] });
const deploymentRecord = {
  version: nextVersion,
  buildNumber: nextBuildNumber,
  type: 'Multi-APK (Split ABI) + Vercel Portal',
  deployedAt: new Date().toISOString(),
  apkFileName: defaultVariant.targetApkName,
  apkSizeBytes: defaultVariant.sizeBytes,
  apkSizeMb: defaultVariant.sizeMb,
  sha256: defaultVariant.sha256,
  apks: apksMetadata,
  notes: changelog,
  archivePath: `archive/apks/${defaultVariant.targetApkName}`,
  githubReleaseUrl: githubReleaseUrl,
  githubDownloadUrl: githubDownloadUrl,
  vercelProductionUrl: 'https://bhajanscapper.vercel.app',
};

historyData.deployments = historyData.deployments || [];
historyData.deployments.push(deploymentRecord);
fs.writeFileSync(deploymentsFilePath, JSON.stringify(historyData, null, 2), 'utf8');

const updatedVersionData = {
  version: nextVersion,
  buildNumber: nextBuildNumber,
  isFirstDeployment: false,
  lastDeployedAt: deploymentRecord.deployedAt,
  apkFileName: defaultVariant.targetApkName,
  apkSizeMb: defaultVariant.sizeMb,
  sha256: defaultVariant.sha256,
  githubReleaseUrl: githubReleaseUrl,
  apks: apksMetadata,
};
fs.writeFileSync(versionFilePath, JSON.stringify(updatedVersionData, null, 2), 'utf8');

// 5. Git Commit & Push + GitHub Release
console.log(`\n[4/5] Publishing Release to GitHub...`);

try {
  const currentBranch = execSync('git branch --show-current', { cwd: rootDir, encoding: 'utf8' }).trim() || 'main';
  execSync('git add .', { cwd: rootDir, stdio: 'inherit' });
  const commitMsg = `chore(release): bump mobile version to v${nextVersion} (build ${nextBuildNumber})`;
  try {
    execSync(`git commit -m "${commitMsg}"`, { cwd: rootDir, stdio: 'inherit' });
  } catch (_) {}
  execSync(`git push origin ${currentBranch}`, { cwd: rootDir, stdio: 'inherit' });
  console.log(`  Pushed version update to branch: ${currentBranch}`);

  // Create GitHub Release with changelog and ALL APK variants attached
  const formattedChangelog = changelog.replace(/"/g, '\\"');
  const releaseAssetArgs = archivedApkPaths.map(p => `"${p}"`).join(' ');
  const ghReleaseCmd = `gh release create v${nextVersion} ${releaseAssetArgs} --title "ANVAY v${nextVersion} (Build ${nextBuildNumber})" --notes "${formattedChangelog}"`;
  console.log(`  Publishing GitHub Release v${nextVersion} with ${archivedApkPaths.length} multi-APK assets...`);
  execSync(ghReleaseCmd, { cwd: rootDir, stdio: 'inherit' });
  console.log(`  GitHub Release Published: ${githubReleaseUrl}`);
} catch (ghErr) {
  console.warn(`  Warning: GitHub Release step encountered an issue: ${ghErr.message}`);
}

// 6. Deploy to Vercel
console.log(`\n[5/5] Deploying to Vercel Production...`);
try {
  execSync('vercel --prod --yes', { cwd: rootDir, stdio: 'inherit' });
  console.log('\n================================================================');
  console.log('  SUCCESSFULLY DEPLOYED MOBILE APK & VERCEL PORTAL!');
  console.log('================================================================');
  console.log(`  App Version:     v${nextVersion} (Build ${nextBuildNumber})`);
  console.log(`  GitHub Release:  ${githubReleaseUrl}`);
  console.log(`  GitHub APK DL:   ${githubDownloadUrl}`);
  console.log(`  Vercel Live:     https://bhajanscapper.vercel.app`);
  console.log(`  Local Archive:   archive/apks/${targetApkName}`);
  console.log(`  SHA-256:         ${sha256Hash}`);
  console.log('================================================================\n');
} catch (err) {
  console.error('\nERROR: Vercel deployment failed!');
  process.exit(1);
}
