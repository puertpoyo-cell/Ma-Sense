// 숏폼 클립 정의. 좌표는 요소 중심(px), 캔버스 1080x1920, 30fps
// 안전 영역: 위 220px, 아래 380px, 오른쪽 140px 안에는 글자를 두지 않는다 (릴스·쇼츠 UI)
const PH = 1428; // .phone 660px 폭일 때 높이
const img = n => `<img src="img/${n}.png">`;
const T = (cls, html) => ({ cls: 't ' + cls, html });

// 글자: t0에 아래에서 올라와 t1에 사라진다
function txt(cls, html, y, t0, t1, opt = {}) {
  const k = [[t0, { o: 0, y: y + 36 }], [t0 + .5, { o: 1, y }]];
  if (t1 != null) k.push([t1 - .35, { o: 1, y }], [t1, { o: 0, y: y - 18 }]);
  return { ...T(cls, html), keys: k, ...opt };
}
// 폰: 아래에서 올라와 자리 잡고, extra 키를 더한 뒤 t1에 사라진다
function phone(name, t0, t1, extra = [], opt = {}) {
  const y = opt.y || 1290;
  const from = opt.from || 'bottom';
  const start = from === 'right' ? { o: 0, x: 1500, y, s: 1 } : { o: 0, x: 540, y: 2400, s: 1 };
  const k = [[t0, start], [t0 + .7, { o: 1, x: 540, y, s: 1 }], ...extra];
  if (t1 != null) k.push([t1 - .4, {}], [t1, { o: 0 }]);
  return { cls: 'phone', html: img(name), keys: fix(k) };
}
// 빈 키는 앞 키의 값을 이어받게 한다
function fix(k) { let last = {}; return k.map(([t, p]) => { last = { ...last, ...p }; return [t, { ...last }]; }); }
// 폰 안의 지점(fx, fy: 0~1)을 화면 (tx, ty)로 가져오는 키
function zoomTo(fx, fy, s, tx = 540, ty = 1150) {
  return { s, x: tx - (fx - .5) * 660 * s, y: ty - (fy - .5) * PH * s };
}
function endCard(t0, dur, line2) {
  return [
    { cls: '', html: '<img class="icon" src="img/icon1024.png">', keys: [[t0, { o: 0, y: 640, s: .85 }], [t0 + .6, { o: 1, y: 600, s: 1 }]] },
    txt('h', '마선생', 840, t0 + .2),
    txt('s', '처방은 의사가, 기록은 마선생이.', 960, t0 + .4),
    { cls: 't', html: `<span class="pill">${line2}</span>`, keys: [[t0 + .8, { o: 0, y: 1130 }], [t0 + 1.3, { o: 1, y: 1100 }]] },
    txt('xs', '회원가입 없음 · 서버 없음 · 기록은 내 기기와 내 iCloud에만', 1240, t0 + 1.1),
    txt('xs', '마선생은 의학적 조언이나 진단을 하지 않는 기록 도구입니다.<br>처방과 치료는 의사와 상의하세요.', 1440, t0 + 1.3),
  ];
}
const AFTER = typeof location !== 'undefined' && new URLSearchParams(location.search).has('after');
const LAUNCH = AFTER ? 'App Store에서 마선생을 찾아 주세요' : '1월 5일 App Store 출시';

const CLIPS = {
  // 1. 출시 소개 (출시일·출시 주)
  launch: {
    dur: 22,
    els: [
      { cls: '', html: '<img class="coach" src="img/gentle.svg">', keys: [[0, { o: 0, y: 600, s: .9 }], [.6, { o: 1, y: 560, s: 1 }], [3.0, { o: 1 }], [3.4, { o: 0 }]] },
      txt('h', '처방은 의사가,', 840, .4, 3.4),
      txt('h acc', '기록은 마선생이.', 970, 1.1, 3.4),
      txt('s', '주 1회 주사 치료 기록 앱', 1120, 1.8, 3.4),

      txt('m', '다음 투약까지, 한눈에', 400, 3.5, 6.6),
      phone('01-today', 3.5, 6.6, [[4.8, { s: 1 }], [6.2, zoomTo(.5, .3, 1.3, 540, 1220)]]),

      txt('m', '어느 부위에 맞았는지', 400, 6.6, 9.4),
      phone('02-sheet.dose', 6.6, 9.4, [[7.6, { s: 1 }], [9.0, zoomTo(.5, .8, 1.35, 540, 1270)]], { from: 'right' }),

      txt('m', '투약 후 24·48시간 컨디션', 400, 9.4, 12.2),
      phone('03-sheet.condition', 9.4, 12.2, [[10.4, {}], [11.8, { y: 1220 }]], { from: 'right' }),

      txt('m', '단백질과 근력운동도 함께', 400, 12.2, 15.0),
      phone('06-sheet.protein', 12.2, 15.0, [[13.2, {}], [14.6, { y: 1220 }]], { from: 'right' }),

      txt('m', '진료 전, 리포트 한 장', 400, 15.0, 18.2),
      phone('05-report', 15.0, 18.2, [[16.0, {}], [17.8, { y: 1230 }]], { from: 'right' }),

      ...endCard(18.3, 3.7, LAUNCH),
    ],
  },

  // 2. 진료실 장면 (예고 1, 12/22)
  clinic: {
    dur: 19,
    els: [
      txt('lab', '진료실에서', 640, .2, 4.0),
      txt('h', '“지난번엔 언제,<br>어디에 맞으셨어요?”', 860, .6, 4.0),
      txt('s', '막상 물어보시면 잘 떠오르지 않습니다.', 1080, 1.8, 4.0),

      txt('m', '투약일과 부위가<br>날짜순으로 남고', 380, 4.1, 8.4),
      phone('04-history.dose', 4.1, 8.4, [[5.4, { y: 1290 }], [8.0, { y: 1220 }]], { y: 1290 }),

      txt('m', '투약 후 컨디션까지', 400, 8.4, 11.6),
      phone('03-sheet.condition', 8.4, 11.6, [[9.4, {}], [11.2, { y: 1220 }]], { from: 'right' }),

      txt('m', '진료 전에는<br>리포트 한 장으로', 380, 11.6, 15.0),
      phone('05-report', 11.6, 15.0, [[12.6, { y: 1290 }], [14.6, { y: 1230 }]], { from: 'right', y: 1290 }),

      ...endCard(15.1, 3.9, LAUNCH),
    ],
  },

  // 3. 주사 부위 (예고 2, 12/29)
  site: {
    dur: 17,
    els: [
      { cls: '', html: '<img class="coach" src="img/thinking.svg">', keys: [[0, { o: 0, y: 600, s: .9 }], [.6, { o: 1, y: 560, s: 1 }], [3.2, { o: 1 }], [3.6, { o: 0 }]] },
      txt('h', '이번 주는<br>어느 쪽이었더라', 880, .4, 3.6),

      txt('m', '맞은 부위를<br>몸 그림에 남기고', 380, 3.7, 8.2),
      phone('02-sheet.dose', 3.7, 8.2, [[4.8, { y: 1290 }], [7.8, zoomTo(.5, .82, 1.5, 540, 1220)]], { y: 1290 }),

      txt('m', '다음 투약 날에는<br>지난 부위가 먼저 보입니다', 380, 8.2, 12.4),
      phone('01-today', 8.2, 12.4, [[9.2, { y: 1290 }], [12.0, zoomTo(.6, .5, 1.45, 540, 1200)]], { from: 'right', y: 1290 }),

      ...endCard(12.5, 4.5, LAUNCH).map((e, i) => i === 5 ? txt('xs', '주사 방법과 부위는 의료진 안내를 따르세요.<br>마선생은 기록만 돕습니다.', 1440, 12.5 + 1.3) : e),
    ],
  },

  // 4. 서버 없음 + 워치 (출시 주)
  privacy: {
    dur: 19,
    els: [
      txt('h', '회원가입 없음', 720, .3, 4.0),
      txt('h', '서버 없음', 860, .9, 4.0),
      txt('h', '분석 도구 없음', 1000, 1.5, 4.0),
      txt('s', '기록은 내 iPhone과 내 iCloud에만 있습니다.', 1170, 2.2, 4.0),

      txt('m', '폰 여러 대, 워치까지<br>내 iCloud로 이어서', 380, 4.1, 9.6),
      phone('01-today', 4.1, 9.6, [[5.2, { x: 540 }], [6.6, { x: 400, s: .9 }], [9.2, { x: 380 }]], { y: 1290 }),
      { cls: 'watch', html: img('01-watch.root'), keys: fix([[5.9, { o: 0, x: 900, y: 1340, s: .7 }], [6.7, { o: 1, x: 760, y: 1300, s: .82 }], [9.2, { x: 770 }], [9.6, { o: 0 }]]) },

      txt('m', '손목에서 한 번에 기록', 400, 9.7, 14.6),
      { cls: 'watch', html: img('02-watch.doseLog'), keys: fix([[9.7, { o: 0, x: 540, y: 1250, s: .9 }], [10.4, { o: 1, x: 540, y: 1150, s: 1.15 }], [11.8, {}], [12.3, { o: 0, x: 300 }]]) },
      { cls: 'watch', html: img('03-watch.condition'), keys: fix([[11.8, { o: 0, x: 800, y: 1150, s: 1.15 }], [12.4, { o: 1, x: 540 }], [14.2, {}], [14.6, { o: 0 }]]) },

      ...endCard(14.7, 4.3, LAUNCH),
    ],
  },
};
if (typeof module !== 'undefined') module.exports = CLIPS;
