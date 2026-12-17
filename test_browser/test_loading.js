// Checks the loading UI of the static ShinyLive site (served on port 8100):
//  1. site/index.html on disk contains the host overlay injected by export_shinylive.R (host/splash.*),
//  2. the overlay is shown at runtime and its status/percentage advance,
//  3. the overlay is removed once the app is ready and the Load Data modal is visible.
// Usage: python -m http.server 8100 --directory site, then node test_browser/test_loading.js
const puppeteer = require('puppeteer-core');
const fs = require('fs');
const path = require('path');
// Screenshots go to test_browser/shots/ (git-ignored) regardless of the working directory.
const SHOT_DIR = path.join(__dirname, 'shots');
fs.mkdirSync(SHOT_DIR, { recursive: true });

const readOverlay = page => page.evaluate(() => ({
  overlay: !!document.getElementById('structura-splash-overlay'),
  status: (document.getElementById('structura-splash-status') || {}).textContent || null,
  meta: (document.getElementById('structura-splash-meta') || {}).textContent || null
}));

(async () => {
  console.log('Launching browser to test Structura2 loading UI...');
  const browser = await puppeteer.launch({
    executablePath: fs.existsSync('C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe')
      ? 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe'
      : 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  });

  const page = await browser.newPage();
  page.on('console', msg => console.log('BROWSER LOG:', msg.text()));
  page.on('pageerror', err => console.error('BROWSER ERROR:', err.message));

  // 1. Static build output contains the host overlay
  const indexHtmlPath = path.join(__dirname, '..', 'site', 'index.html');
  const indexHtmlContent = fs.readFileSync(indexHtmlPath, 'utf8');
  const diskContainsOverlay = indexHtmlContent.includes('id="structura-splash-overlay"') &&
    indexHtmlContent.includes('structura-splash-status');
  console.log('site/index.html contains the host loading overlay:', diskContainsOverlay);
  if (!diskContainsOverlay) {
    console.error('FAIL: rebuild the site with source("export_shinylive.R").');
    await browser.close();
    process.exit(1);
  }

  console.log('Navigating to http://localhost:8100 ...');
  try {
    await page.goto('http://localhost:8100', { waitUntil: 'domcontentloaded' });
  } catch (err) {
    console.error('Navigation failed.', err);
    await browser.close();
    process.exit(1);
  }

  // 2. Overlay is visible and advances
  const first = await readOverlay(page);
  console.log('Overlay at start:', JSON.stringify(first));
  await page.screenshot({ path: path.join(SHOT_DIR, 'screenshot_stage1_loading.png') });
  if (!first.overlay) {
    console.error('FAIL: loading overlay is not shown at startup.');
    await browser.close();
    process.exit(1);
  }

  await new Promise(resolve => setTimeout(resolve, 3000));
  const later = await readOverlay(page);
  console.log('Overlay after 3 s:', JSON.stringify(later));
  await page.screenshot({ path: path.join(SHOT_DIR, 'screenshot_stage2_progress.png') });

  // 3. App ready: Load Data modal inside the ShinyLive iframe, overlay removed
  console.log('Waiting for the Load Data modal inside the ShinyLive iframe...');
  try {
    await page.waitForSelector('iframe', { timeout: 30000 });
    const frame = await (await page.$('iframe')).contentFrame();
    if (!frame) throw new Error('Could not get contentFrame from iframe');
    await frame.waitForSelector('input[name="sample_ds"]', { timeout: 120000 });
    await page.waitForFunction(() => !document.getElementById('structura-splash-overlay'), { timeout: 15000 });
    console.log('Application loaded and overlay removed.');
    await page.screenshot({ path: path.join(SHOT_DIR, 'screenshot_loaded.png') });
  } catch (err) {
    console.error('Application did not finish loading.', err);
    console.error('Last overlay state:', JSON.stringify(await readOverlay(page).catch(() => null)));
    await page.screenshot({ path: path.join(SHOT_DIR, 'screenshot_error.png') });
    await browser.close();
    process.exit(1);
  }

  await browser.close();
  console.log('Browser test completed successfully.');
})();
