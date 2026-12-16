// Imprime une page HTML en PDF avec le Chromium de Playwright (format défini par les règles @page du document).
// Attend les polices web et refuse d'imprimer si Fraunces ou Public Sans n'a pas pu être chargée ; vérifie ensuite
// qu'aucune page (section.page) ne déborde sur son pied de page : sinon, sortie en erreur.
// Usage : node html_vers_pdf.js <entree.html> <sortie.pdf>
const { chromium } = require('playwright');
const path = require('path');
const POLICES = ['Fraunces', 'Public Sans'];
(async () => {
  const [, , entree, sortie] = process.argv;
  const navigateur = await chromium.launch();
  const page = await navigateur.newPage();
  await page.emulateMedia({ media: 'print' });
  await page.goto('file://' + path.resolve(entree), { waitUntil: 'networkidle' });
  const chargees = await page.evaluate(async () => {
    await document.fonts.ready;
    return [...document.fonts].filter((f) => f.status === 'loaded').map((f) => f.family.replace(/["']/g, ''));
  });
  const manquantes = POLICES.filter((p) => !chargees.includes(p));
  if (manquantes.length) {
    console.error('Polices non chargées : ' + manquantes.join(', '));
    await navigateur.close(); process.exit(3);
  }
  const debords = await page.evaluate(() => {
    const out = [];
    document.querySelectorAll('section.page').forEach((s, i) => {
      const pied = s.querySelector('.pied');
      const limite = pied ? pied.getBoundingClientRect().top : s.getBoundingClientRect().bottom;
      let bas = 0;
      for (const e of s.children) { if (e !== pied) bas = Math.max(bas, e.getBoundingClientRect().bottom); }
      if (bas > limite - 2) out.push(`page HTML ${i + 1} : contenu jusqu'à ${bas.toFixed(0)} px, pied à ${limite.toFixed(0)} px`);
    });
    return out;
  });
  if (debords.length) { console.error('Débordement :\n' + debords.join('\n')); await navigateur.close(); process.exit(2); }
  await page.pdf({ path: sortie, preferCSSPageSize: true, printBackground: true });
  await navigateur.close();
})().catch((e) => { console.error(e); process.exit(1); });
