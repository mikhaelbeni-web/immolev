// Imprime une page HTML en PDF avec le Chromium de Playwright (format défini par les règles @page du document).
// Vérifie d'abord qu'aucune page (section.page) ne déborde sur son pied de page : sinon, sortie en erreur.
// Usage : node html_vers_pdf.js <entree.html> <sortie.pdf>
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const [, , entree, sortie] = process.argv;
  const navigateur = await chromium.launch();
  const page = await navigateur.newPage();
  await page.emulateMedia({ media: 'print' });
  await page.goto('file://' + path.resolve(entree), { waitUntil: 'networkidle' });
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
