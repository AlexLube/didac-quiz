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
const log = (m) => fs.appendFileSync(`${out}/log.txt`, m + '\n');
const text = async () => (await sem()).map(e => e.l).join(' | ');
const clickAny = async (re, minY = 0) => {
  const m = (await sem()).filter(e => new RegExp(re, 'i').test(e.l) && e.y > minY && e.w < 340);
  if (!m.length) return false; await p.mouse.click(m[0].x, m[0].y); await p.waitForTimeout(1500); return true;
};
const goHome = async () => { for (let i = 0; i < 4; i++) { await clickAny('^(Back|Atrás)$'); } };
await shot('01-hoy');
await p.mouse.move(180, 400); await p.mouse.wheel(0, 450); await shot('02-cartelera');
await p.mouse.wheel(0, -2000); await p.waitForTimeout(800);
const play = (await sem()).filter(e => /JUGAR|PLAY/.test(e.l) && e.w < 340)[0];
if (play) await p.mouse.click(play.x, play.y); else await p.mouse.click(180, 330);
await p.waitForTimeout(2500);
let gotQ = false, gotSol = false, gotRes = false;
for (let n = 0; n < 14; n++) {
  const t = await text();
  log(`q${n}: ${t.slice(0, 300)}`);
  if (/Pregunta \d+ de|Question \d+ of/i.test(t)) {
    const trailer = /tráiler|trailer/i.test(t);
    if (!gotQ && !trailer) { await shot('03-pregunta'); gotQ = true; }
    const opt = (await sem()).filter(e => /^A /.test(e.l))[0];
    if (opt) { await p.mouse.click(opt.x, opt.y); await p.waitForTimeout(1500);
      if (!gotSol && gotQ) { await shot('04-acierto'); gotSol = true; } }
    await clickAny('siguiente|next|continuar|continue|resultado|result|finalizar|finish', 300);
  } else if (!gotRes && n > 1) { await shot('05-resultado'); gotRes = true; log('RESULTADO ' + t.slice(0, 300)); break; }
  else { await clickAny('siguiente|next|continuar|continue|resultado|finalizar', 300); }
}
await goHome();
await shot('06-vuelta');
if (await clickAny('^(Rankings)$')) await shot('07-ranking');
if (await clickAny('^(Perfil|Profile)$')) await shot('08-perfil');
await clickAny('^(Hoy|Today)$');
await p.mouse.move(180, 400); await p.mouse.wheel(0, 450); await p.waitForTimeout(800);
for (const [re, name] of [['Colección|Collection', '09-coleccion'], ['Película misteriosa|Mystery film', '10-misteriosa'], ['Duelos|Duels', '11-duelos']]) {
  if (await clickAny(re, 150)) { await shot(name); await goHome(); await p.mouse.move(180, 400); await p.mouse.wheel(0, 450); await p.waitForTimeout(800); }
  else log('NO ' + re);
}
await b.close();
