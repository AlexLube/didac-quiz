import { chromium } from 'playwright';
import fs from 'fs';
const URL = process.env.SITE;
const LANG = process.env.LANG_CODE || 'es';
const out = `${process.env.OUT || 'shots'}/${LANG}`;
fs.mkdirSync(out, { recursive: true });
const b = await chromium.launch();
const ctx = await b.newContext({ viewport: { width: 360, height: 720 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true, locale: LANG === 'es' ? 'es-ES' : 'en-US' });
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
const log = (m) => fs.appendFileSync(`${out}/log.txt`, m + '\n');
const text = async () => (await sem()).map(e => e.l).join(' | ');
const clickAny = async (re, minY = 0) => {
  const m = (await sem()).filter(e => new RegExp(re, 'i').test(e.l) && e.y > minY && e.w < 340);
  if (!m.length) return false; await p.mouse.click(m[0].x, m[0].y); await p.waitForTimeout(1500); return true;
};
const goHome = async () => { for (let i = 0; i < 4; i++) { await clickAny('^(Back|Atrás)$'); } };
await shot('01-hoy');
await p.mouse.move(180, 400);
await p.mouse.wheel(0, 500); await shot('02-cartelera');
await p.mouse.wheel(0, 500); await shot('02b-cartelera');
await p.mouse.wheel(0, -3000); await p.waitForTimeout(800);
const play = (await sem()).filter(e => /JUGAR|PLAY/.test(e.l) && e.w < 340)[0];
if (play) await p.mouse.click(play.x, play.y); else await p.mouse.click(180, 330);
await p.waitForTimeout(2500);
for (let n = 1; n <= 13; n++) {
  const all = await sem();
  const t = all.map(e => e.l).join(' | ');
  log(`q${n}: ${t.slice(0, 220)}`);
  if (!/Pregunta \d+ de|Question \d+ of/i.test(t)) { await shot('05-resultado'); log('RESULTADO ' + t.slice(0, 400)); break; }
  await shot(`q${String(n).padStart(2, '0')}`);
  const bad = /^(Back|Atrás)|Reportar|Report|pts$|^(Fácil|Medio|Difícil|Easy|Medium|Hard)|VS$|\?/i;
  let opt = all.find(e => /^A /.test(e.l)) || all.find(e => e.h >= 48 && e.y > 280 && e.w <= 330 && !bad.test(e.l));
  if (opt) { await p.mouse.click(opt.x, opt.y); await shot(`r${String(n).padStart(2, '0')}`); }
  await p.waitForTimeout(3500);
}
await p.waitForTimeout(2000);
await shot('05b-final');
await p.goto(URL, { waitUntil: 'load' }); await p.waitForTimeout(7000);
await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await p.waitForTimeout(1500);
await shot('06-hoy-tras-jugar');
if (await clickAny('^(Rankings)$')) await shot('07-ranking');
if (await clickAny('^(Perfil|Profile)$')) { await shot('08-perfil'); await p.mouse.move(180, 400); await p.mouse.wheel(0, 600); await shot('08b-perfil'); }
await clickAny('^(Hoy|Today)$');
await p.mouse.move(180, 400); await p.mouse.wheel(0, 900); await shot('09-modos');
for (const [re, name] of [['Colección|Collection', '10-coleccion'], ['Película misteriosa|Mystery film', '11-misteriosa'], ['Duelos|Duels', '12-duelos'], ['Soluciones|Answers|Yesterday', '13-soluciones']]) {
  if (await clickAny(re, 100)) { await shot(name); await clickAny('^(Back|Atrás)$'); await p.mouse.move(180, 400); await p.mouse.wheel(0, 900); await p.waitForTimeout(800); }
  else log('NO ' + re);
}
await b.close();
