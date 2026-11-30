'use strict';

// ── Menü auf dem Handy ──
const toggle = document.querySelector('.nav-toggle');
const nav = document.getElementById('nav');

if (toggle && nav) {
  const setMenu = open => {
    nav.classList.toggle('is-open', open);
    toggle.setAttribute('aria-expanded', String(open));
    toggle.setAttribute('aria-label', open ? 'Menü schließen' : 'Menü öffnen');
  };

  toggle.addEventListener('click', () => setMenu(!nav.classList.contains('is-open')));
  nav.addEventListener('click', event => {
    if (event.target.closest('a')) setMenu(false);
  });
  document.addEventListener('keydown', event => {
    if (event.key === 'Escape' && nav.classList.contains('is-open')) {
      setMenu(false);
      toggle.focus();
    }
  });
}

// ── Linie unter der Kopfzeile, sobald gescrollt wird ──
const header = document.querySelector('.header');
const updateHeader = () => header.classList.toggle('is-scrolled', window.scrollY > 8);
window.addEventListener('scroll', updateHeader, { passive: true });
updateHeader();

// ── FAQ: Antworten weich auf- und zuklappen ──
const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
document.querySelectorAll('.faq__list details').forEach(details => {
  const summary = details.querySelector('summary');
  const answer = details.querySelector('p');
  let running = null;

  const animate = (from, to, opening) => {
    running?.cancel();
    details.classList.toggle('is-closing', !opening);
    details.style.overflow = 'hidden';
    const duration = opening ? 380 : 260;
    running = details.animate(
      { height: [`${from}px`, `${to}px`] },
      { duration, easing: 'cubic-bezier(0.16, 1, 0.3, 1)' }
    );
    answer.animate(
      { opacity: opening ? [0, 1] : [1, 0], transform: opening ? ['translateY(-6px)', 'none'] : ['none', 'translateY(-6px)'] },
      { duration, easing: 'ease-out' }
    );
    running.onfinish = () => {
      if (!opening) details.open = false;
      details.classList.remove('is-closing');
      details.style.overflow = '';
      running = null;
    };
  };

  summary.addEventListener('click', event => {
    if (reduceMotion.matches) return;
    event.preventDefault();
    const from = details.offsetHeight;
    const closing = details.open && !details.classList.contains('is-closing');
    if (closing) {
      const border = details.offsetHeight - details.clientHeight;
      animate(from, summary.offsetHeight + border, false);
    } else {
      details.classList.remove('is-closing');
      running?.cancel();
      details.open = true;
      animate(from, details.offsetHeight, true);
    }
  });
});

// ── Beispiel-Heatmap (Beispieldaten, keine echte Messung) ──
// Druckwerte auf einem 64 × 64-Raster, 0 bis z (Basis 36). Vorne ist oben.
// Werden ersetzt, sobald es echte Messbilder vom Prototyp gibt.
const mockmap = document.querySelector('.js-mockmap');
if (mockmap) {
  const DATA = [
    '0221000000000000000000000000000000000000000000000000000000001110',
    '1200000000000000000000000000000000000000000000000000000000000011',
    '2000000000000000000000000000000000000000000000000000000000000001',
    '1000000000000000000000000000000000000000000000000000000000000001',
    '3000000000000000000000000000000000000000000000000000000000110000',
    '3001100000000000000000000000000000000000000000000000000001111000',
    '4112221000000000000000000001000000000000000110000000000001221100',
    '6234442100000000000000000111100000000000112332100000000011222110',
    '8345664210000000000000000121100000000001234565310011100011222111',
    '8447875421000000011111112332100000000012346777533222211012332211',
    '7347887543222122345789998653100000000123567899887655432122333222',
    '634799866544444579cfikljfb742000000012357889abcddb98653333444332',
    '4347999877766679cfjnrvwtoga630000001235789aacihhhgdb975434444333',
    '43578998887789bdhlptxzzxske95200001224579aablrqpnjfdb87544444333',
    '5357899888789cgkoruxyyywtpkf9521222334689abduzzzzwmeca8665443221',
    '545788888778agmquwyzxvtstsqkd854444445689abhxzzzzzqfeca865432100',
    '645778877767bipuxzzywspprtsoga654444456889bhowzzzzmfeca865431000',
    '645677766667ahotxyywsolloqqmf954443445689abeikxzzykfeb9654321000',
    '6445555555569flqtttrokhgjlkhb632222345689aabbdtzzqjfda6322111111',
    '6344444334468dimooomkgdceffc7310001235689aaaabjrrhgeb84100001122',
    '5333333223347afiklljhebabbb85200000235689aa9abdfggfda63000000123',
    '63332222222358begijjhea9998631000001245789989aceeedb963100000112',
    '633222222212358begiigdb9887521000001235688889abcdcba853100000000',
    '6322111221101358behigdba876420000001234678899aabba98653210000000',
    '52210011110012358cfhfeba875310000001235689aabbba9876543210000000',
    '51100000000011236adffedb97531000000134579acddcb98765432110000112',
    '400000000011111248bdeeeca753100000023568acefgeb97543221100001234',
    '4100000000111101369bddeda753100000023568aceggeb75433211000012334',
    '62211000112221002479abbb9753100000012468bdeffc853222211011222334',
    '8443222222232100135689998753100000001258acddca631122221112333333',
    '8654333333332210123467887754100000000147abcca8410012221123443322',
    '8554333333332210012358aa97642000000001369bcbb8410012211112343211',
    '633222222222210000136aeeca853100000001369bcdca631011100012222100',
    '411000111111110000038dijgc963100000001368adeec852110000000110000',
    '300000011111000000038flljea73100000001358adffd963110000000000000',
    '300000000000000000038glmkfa74100000001368aceec964210000000000000',
    '300000000000000000028flmjfa74100000001369bccba754210000000000000',
    '300011000000000000028fkljea7410000000137abbba8643210000000000000',
    '300011000000000000028fkljea7310000000148bddca9642100000000000000',
    '300000000000000000039flmje96310000000148dfffda731000000000000000',
    '300000000000000000039glmje9631000000015aehijhd730000000000000000',
    '300000000000000000049gllid9631000000015bgjlmlg930000000000000000',
    '300000000000000000038fjjhd9631000000016cjmopnjc62100000000000000',
    '300000000000000000037chhfca731000000017elprrplf95310000000000000',
    '300000000000000000026aeffda741000000027fmqssrnid9531000000000000',
    '300000000000000000026aeffdb841000000027gnrsrqnjfb741000000000000',
    '300000000000000000027cghfdb841000000027fmppomkigc841000000000000',
    '300000001000000000038dijieb852000000027eknljhggfd941000000000000',
    '300000011000000000038fkljfc953000000016dikieddffe941000000000000',
    '300000011000000000049glnlifb63000000015bfgfdcdfhfb51000000000000',
    '300000000000000000149gmoomje830000000148bddccehjhb51000000000000',
    '300000000000000000149gloppmh9300000000258abcdgikic61000000000000',
    '300000000000000000148ejmopnia30000000013579acehigb51000000000000',
    '300000000000000000036aehklkg82000000001234578accb841000000000000',
    '30000000000000000001358behgd720001100000123345665420000000000000',
    '3000110000000000000012359cca510012210000000011111100000000000000',
    '3000110000000000000000135897310012210000000000000000000000000000',
    '3000000000000000000000013554200012110000000000000000000000000000',
    '3000000000000000000000111211000011100000000000000000000000000000',
    '3000000000000000000001110000000011100000000000000000000000000000',
    '1000000000000000000000000000000000000000000000000000000000000000',
    '1000000000000000000000000000000000000000000000000000000000000002',
    '1100000000000000000000000000000000000000000000000000000000000001',
    '0111000000000000000000000000000000000000000000000000000000001220',
  ];
  const N = DATA.length;
  // Randzellen übernehmen den Wert ihres inneren Nachbarn
  const at = (col, row) => {
    const c = Math.min(N - 2, Math.max(1, col));
    const r = Math.min(N - 2, Math.max(1, row));
    return parseInt(DATA[r][c], 36) / 35;
  };

  // Farbskala der Apps: Blau → Grün → Gelb → Rot
  const colorAt = t => {
    if (t < 1 / 3) { const k = t * 3; return [0, 255 * k, 255 * (1 - k)]; }
    if (t < 2 / 3) { const k = (t - 1 / 3) * 3; return [255 * k, 255, 0]; }
    const k = (t - 2 / 3) * 3;
    return [255, 255 * (1 - k), 0];
  };
  const smooth = t => t * t * (3 - 2 * t);

  const W = mockmap.width;
  const H = mockmap.height;
  const ctx = mockmap.getContext('2d');
  const image = ctx.createImageData(W, H);
  for (let py = 0; py < H; py++) {
    const gy = (py + 0.5) / H * N - 0.5;
    const r0 = Math.floor(gy);
    const fy = smooth(gy - r0);
    for (let px = 0; px < W; px++) {
      const gx = (px + 0.5) / W * N - 0.5;
      const c0 = Math.floor(gx);
      const fx = smooth(gx - c0);
      const top = at(c0, r0) + (at(c0 + 1, r0) - at(c0, r0)) * fx;
      const bottom = at(c0, r0 + 1) + (at(c0 + 1, r0 + 1) - at(c0, r0 + 1)) * fx;
      const [r, g, b] = colorAt(top + (bottom - top) * fy);
      image.data.set([r, g, b, 255], (py * W + px) * 4);
    }
  }
  ctx.putImageData(image, 0, 0);
}

// ── Linien im Dreieck an die Karten anpassen ──
const triangle = document.querySelector('.js-triangle');
if (triangle) {
  const svg = triangle.querySelector(':scope > svg');
  const [toRider, toSaddler, share] = svg.querySelectorAll('line');
  const box = selector => triangle.querySelector(selector).getBoundingClientRect();

  const layout = () => {
    if (getComputedStyle(svg).display === 'none') return;
    const area = triangle.getBoundingClientRect();
    const device = box('.node--device');
    const rider = box('.node--rider');
    const saddler = box('.node--saddler');
    const set = (line, x1, y1, x2, y2) => {
      line.setAttribute('x1', x1 - area.left);
      line.setAttribute('y1', y1 - area.top);
      line.setAttribute('x2', x2 - area.left);
      line.setAttribute('y2', y2 - area.top);
    };
    svg.setAttribute('viewBox', `0 0 ${area.width} ${area.height}`);
    const center = device.left + device.width / 2;
    set(toRider, center - device.width * 0.25, device.bottom, rider.left + rider.width / 2, rider.top);
    set(toSaddler, center + device.width * 0.25, device.bottom, saddler.left + saddler.width / 2, saddler.top);
    const y = rider.top + rider.height / 2;
    set(share, rider.right, y, saddler.left, y);
  };

  layout();
  new ResizeObserver(layout).observe(triangle);
}
