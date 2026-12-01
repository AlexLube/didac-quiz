import { chromium } from 'playwright';
import fs from 'fs';
const URL = process.env.SITE;
const LANG = process.env.LANG_CODE || 'es';
const out = `${process.env.OUT || 'shots'}/${LANG}`;
fs.mkdirSync(out, { recursive: true });
const b = await chromium.launch();
const ctx = await b.newContext({ viewport: { width: 360, height: 640 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true, locale: LANG === 'es' ? 'es-ES' : 'en-US' });
const p = await ctx.newPage();
const sem = () => p.evaluate(() => [...document.querySelectorAll('flt-semantics')].map(e => {
  const r = e.getBoundingClientRect();
  return { l: (e.getAttribute('aria-label') || e.innerText || '').trim().replace(/\s+/g, ' '), x: r.x + r.width / 2, y: r.y + r.height / 2, w: r.width, h: r.height };
}).filter(e => e.l && e.w > 0));
const shot = async (n) => { await p.waitForTimeout(1200); await p.screenshot({ path: `${out}/${n}.png` }); fs.writeFileSync(`${out}/${n}.txt`, (await sem()).map(e => `${Math.round(e.x)},${Math.round(e.y)} ${e.w|0}x${e.h|0} ${e.l}`).join('\n')); };
const click = async (re, nth = 0) => {
  const m = (await sem()).filter(e => new RegExp(re, 'i').test(e.l));
  if (!m[nth]) { fs.appendFileSync(`${out}/log.txt`, `NO ENCONTRADO ${re}\n`); return false; }
  await p.mouse.click(m[nth].x, m[nth].y); await p.waitForTimeout(1500); return true;
};
await p.goto(URL, { waitUntil: 'load' });
await p.waitForTimeout(7000);
await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
await p.waitForTimeout(1500);
await shot('01-hoy');
await p.mouse.move(180, 400); await p.mouse.wheel(0, 500); await shot('02-hoy-cartelera');
await p.mouse.wheel(0, -2000);
await click('^(JUGAR|PLAY)'); await shot('03-pregunta');
for (let i = 0; i < 3; i++) {
  const s = await sem();
  fs.appendFileSync(`${out}/log.txt`, `paso ${i}: ${s.map(e => e.l).join(' | ')}\n`);
  const opt = s.filter(e => e.h > 40 && e.y > 250 && e.w > 200)[0];
  if (opt) { await p.mouse.click(opt.x, opt.y); await shot(`04-resp-${i}`); }
}
await b.close();
