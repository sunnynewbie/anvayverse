// Writes the version, APK sizes, file names and checksum of a release into the
// website. deploy.js calls it; run it on its own to re-apply version.json.
const fs = require('fs');
const path = require('path');

const publicDir = path.join(__dirname, '..', 'public');

function rewrite(file, rules) {
  const filePath = path.join(publicDir, file);
  let text = fs.readFileSync(filePath, 'utf8');
  for (const [pattern, replacement] of rules) text = text.replace(pattern, replacement);
  fs.writeFileSync(filePath, text, 'utf8');
}

function updateSiteVersion({ version, buildNumber, apks }) {
  const { arm64 } = apks;
  const label = `v${version} • ${arm64.sizeMb} MB`;
  const entries = Object.entries(apks);
  // "(v0.11)" at the end of the home page's two download headings, in any language.
  const heading = /((?:heroCtaDownload|downloadTitle)(?:">|: ')[^<'\n]*\(v)[\d.]+(\))/g;

  rewrite('index.html', [
    [heading, `$1${version}$2`],
    ...entries.map(([arch, apk]) => [
      new RegExp(`(<div class="sw-apk-size">)[^<]*(</div>\\s*<a href="/download\\?arch=${arch}")`),
      `$1${apk.sizeMb} MB$2`,
    ]),
    [/(id="sha256-text">)[^<]*/, `$1${arm64.sha256}`],
  ]);

  rewrite(path.join('js', 'story-world.js'), [[heading, `$1${version}$2`]]);

  rewrite('legacy.html', [
    ...entries.flatMap(([arch, apk]) => {
      const suffix = apk.fileName.replace(/^anvay-v[\d.]+-|\.apk$/g, '');
      return [
        [new RegExp(`/downloads/anvay-v[\\d.]+-${suffix}\\.apk`, 'g'), `/downloads/${apk.fileName}`],
        [new RegExp(`download="anvay-v[\\d.]+-${suffix}\\.apk"`, 'g'), `download="${apk.fileName}"`],
        [new RegExp(`(<div id="apk-size-${arch}"[^>]*>)[^<]*`, 'g'), `$1${apk.sizeMb} MB`],
      ];
    }),
    [/(data-i18n="btnDownloadApk(?:Card)?">Download APK \()[^)]*/g, `$1${label}`],
    [/<span>Android Version .*? \(Build .*?\)<\/span>/g, `<span>Android Version ${version} (Build ${buildNumber})</span>`],
    [/(id="apk-sha256-code">)[^<]*/, `$1${arm64.sha256.toUpperCase()}`],
  ]);

  rewrite(path.join('js', 'app.js'), [
    [/(btnDownloadApk(?:Card)?:\s*'Download APK \()[^)]*/g, `$1${label}`],
    [/filename:\s*'anvay-v.*?\.apk'/g, `filename: '${arm64.fileName}'`],
    [/version:\s*'[\d.]+'/g, `version: '${version}'`],
  ]);
}

module.exports = updateSiteVersion;

if (require.main === module) {
  updateSiteVersion(require('../version.json'));
  console.log('Website updated from version.json');
}
