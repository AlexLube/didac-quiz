import { chromium } from 'playwright';
import fs from 'fs';
const URL = process.env.SITE;
const out = process.env.OUT || 'shots';
fs.mkdirSync(out, { recursive: true });
const b = await chromium.launch();
const ctx = await b.newContext({ viewport: { width: 360, height: 640 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true, locale: 'es-ES' });
const p = await ctx.newPage();
const log = [];
p.on('console', m => log.push(m.text()));
await p.goto(URL, { waitUntil: 'load' });
await p.waitForTimeout(6000);
await p.screenshot({ path: `${out}/00-inicio.png` });
// activa accesibilidad de Flutter
await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
await p.waitForTimeout(1500);
const dump = async (n) => {
  const t = await p.evaluate(() => [...document.querySelectorAll('flt-semantics')].map(e => `${e.getAttribute('role')||''}|${(e.getAttribute('aria-label')||e.innerText||'').trim()}`).filter(x => x.split('|')[1]).join('\n'));
  fs.writeFileSync(`${out}/${n}.txt`, t);
};
await dump('00-semantica');
await p.waitForTimeout(3000);
await p.screenshot({ path: `${out}/01-despues.png` });
await dump('01-semantica');
fs.writeFileSync(`${out}/console.txt`, log.join('\n'));
await b.close();
