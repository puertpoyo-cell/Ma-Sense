// 주간 정보 글 카드(1080x1350 PNG)를 찍는다. docs/MARKETING.md 5
// 사용: python3 scripts/marketing_posts.py html <폴더> 로 cards.html을 만든 뒤 node scripts/render_cards.js <폴더>
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const dir = path.resolve(process.argv[2]);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1080, height: 1350 }, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(dir, 'cards.html'));
  await page.waitForTimeout(500);
  const ids = await page.$$eval('.c', els => els.map(e => e.id));
  for (const id of ids) {
    await (await page.$('[id="' + id + '"]')).screenshot({ path: path.join(dir, id + '.png') });
  }
  console.log('made', ids.length, 'cards');
  await browser.close();
})();
