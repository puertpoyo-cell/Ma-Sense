// 마케팅 인쇄물(의원 안내 키트)을 HTML에서 PDF·PNG로 만든다. docs/MARKETING.md 4
// 사용: node scripts/make_marketing_kit.js <출력 폴더>
// Playwright(Chromium)와 한글 글꼴(Noto Sans KR 등)이 있는 환경에서 돌린다. 앱 빌드와 무관하다
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');

(async () => {
  const out = process.argv[2] || 'marketing-out';
  fs.mkdirSync(out, { recursive: true });
  const kit = path.resolve(__dirname, '..', 'docs', 'marketing', 'clinic-kit');
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 794, height: 1123 }, deviceScaleFactor: 2 });
  for (const name of ['clinic-onepager', 'patient-card']) {
    await page.goto('file://' + path.join(kit, name + '.html'));
    await page.waitForTimeout(300);
    await page.pdf({ path: path.join(out, name + '.pdf'), format: 'A4', printBackground: true, preferCSSPageSize: true });
    await page.screenshot({ path: path.join(out, name + '.png'), fullPage: true });
    console.log('made', name);
  }
  await browser.close();
})();
