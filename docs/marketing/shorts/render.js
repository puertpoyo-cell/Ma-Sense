// 숏폼 클립 렌더러. make.sh가 부른다. docs/marketing/SHORTS.md
// node render.js <clip> <out.mp4> [--stills t1,t2,...]
const { chromium } = require('playwright');
const { spawn } = require('child_process');
const path = require('path');
(async () => {
  const [clip, out, flag, list] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1080, height: 1920 }, deviceScaleFactor: Number(process.env.SCALE || 2) }); // 2 = 2160x3840 (4K 세로)
  await page.goto('file://' + path.join(__dirname, 'clip.html') + '?clip=' + clip.replace(':after', '&after'));
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(800);
  const stage = await page.$('#stage');
  if (flag === '--stills') {
    for (const t of list.split(',').map(Number)) {
      await page.evaluate(t => render(t), t);
      await stage.screenshot({ path: `${out}-${t}.jpg`, type: 'jpeg', quality: 80 });
    }
    await browser.close(); return;
  }
  const fps = 30, dur = await page.evaluate(() => window.DURATION);
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(fps), '-c:v', 'png', '-i', '-',
    '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo',
    '-c:v', 'libx264', '-preset', 'slow', '-crf', '16', '-pix_fmt', 'yuv420p', '-profile:v', 'high', '-r', String(fps),
    '-c:a', 'aac', '-b:a', '128k', '-shortest', '-movflags', '+faststart', out], { stdio: ['pipe', 'inherit', 'inherit'] });
  const n = Math.round(dur * fps);
  for (let i = 0; i < n; i++) {
    await page.evaluate(t => render(t), i / fps);
    const buf = await stage.screenshot({ type: 'png' });
    if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
  }
  ff.stdin.end();
  await new Promise(r => ff.on('close', r));
  await browser.close();
  console.log('done', clip, n, 'frames');
})();
