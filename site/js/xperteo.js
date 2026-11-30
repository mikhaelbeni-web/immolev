// Lecture d'un compte rendu « Préconisations Résidence Le Belleville » d'Xperteo, collé depuis Outlook ou Gmail.
// Entrée : une liste de lignes de texte (une cellule de tableau, un paragraphe ou une puce par ligne).
// Sortie : { date, mois: [{ mois, tableaux: [{ Nuitées: {n, pickup, yoy, n1}, TO: …, CA: …, PM: …, RevPAR: … }], analyse, recommandations }] }
// Chaque mois porte deux tableaux dans les mails Xperteo ; ils sont gardés dans l'ordre du mail.

const MOIS = ['JANVIER', 'FEVRIER', 'MARS', 'AVRIL', 'MAI', 'JUIN', 'JUILLET', 'AOUT', 'SEPTEMBRE', 'OCTOBRE', 'NOVEMBRE', 'DECEMBRE'];
const NOMS = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
const INDICATEURS = ['Nuitées', 'TO', 'CA', 'PM', 'RevPAR'];
const COLONNES = ['n', 'pickup', 'yoy', 'n1'];
const ENTETES = /^(N|Pick-up vs S-1|vs YOY N-1|vs N-1|CUMUL \d{4})$/i;

const sansAccent = (t) => t.normalize('NFD').replace(/[̀-ͯ]/g, '');
const nettoyer = (t) => String(t || '').replace(/ /g, ' ').replace(/\s+/g, ' ').trim();

export function nombre(t) {
  const s = nettoyer(t).replace(/\s/g, '').replace('%', '').replace(',', '.').replace(/[−–]/g, '-');
  return /^-?\d+(\.\d+)?$/.test(s) ? Number(s) : null;
}

function moisDe(ligne) {
  const m = sansAccent(nettoyer(ligne)).toUpperCase().replace(/[^A-Z ]/g, '').trim();
  const i = MOIS.indexOf(m);
  return i < 0 ? null : NOMS[i];
}

export function lireLignes(lignes) {
  const L = lignes.map(nettoyer).filter(Boolean);
  const resultat = { date: null, mois: [] };
  for (const l of L) {
    const d = l.match(/Pr[ée]conisations.*?(\d{2})\/(\d{2})\/(\d{4})/i);
    if (d) { resultat.date = `${d[3]}-${d[2]}-${d[1]}`; break; }
  }
  let courant = null, zone = 'analyse';
  for (let i = 0; i < L.length; i++) {
    const l = L[i];
    const m = moisDe(l);
    if (m) {
      courant = { mois: m, tableaux: [], analyse: [], recommandations: [] };
      resultat.mois.push(courant);
      zone = 'analyse';
      continue;
    }
    if (!courant) continue;
    const ind = INDICATEURS.find((x) => x.toLowerCase() === l.toLowerCase());
    if (ind) {
      const valeurs = L.slice(i + 1, i + 5).map(nombre);
      if (valeurs.every((v) => v !== null)) {
        // Un tableau commence à « Nuitées » ; les autres indicateurs complètent le dernier tableau ouvert.
        if (ind === 'Nuitées' || !courant.tableaux.length || courant.tableaux.at(-1)[ind]) courant.tableaux.push({});
        courant.tableaux.at(-1)[ind] = Object.fromEntries(COLONNES.map((c, k) => [c, valeurs[k]]));
        i += 4;
        zone = 'analyse';
        continue;
      }
    }
    if (ENTETES.test(l)) continue;
    if (/^Recommandations?\s*:?$/i.test(l)) { zone = 'recommandations'; continue; }
    if (!courant.tableaux.length) continue;
    if (/^(Cordialement|Bien à vous|Belle journée)/i.test(l)) { courant = null; continue; }
    courant[zone].push(l.replace(/^Recommandations?\s*:\s*/i, ''));
  }
  resultat.mois = resultat.mois.filter((m) => m.tableaux.length)
    .map((m) => ({ ...m, analyse: m.analyse.join(' '), recommandations: m.recommandations }));
  return resultat;
}

// Texte brut (copie sans mise en forme) : une valeur par ligne, ou des cellules séparées par des tabulations.
export function lireTexte(texte) {
  return lireLignes(String(texte || '').split(/\r?\n|\t/));
}

// HTML (copie depuis Outlook ou Gmail) : on parcourt cellules, paragraphes, puces et titres dans l'ordre du mail.
export function lireHtml(html, analyseurDom) {
  const doc = analyseurDom.parseFromString(html, 'text/html');
  const lignes = [];
  const blocs = 'td,th,p,li,h1,h2,h3,h4,div';
  doc.querySelectorAll(blocs).forEach((el) => {
    if (el.querySelector(blocs)) return;  // seulement les blocs les plus fins, pour ne pas lire deux fois le même texte
    lignes.push(el.textContent);
  });
  return lireLignes(lignes);
}

// Résumé d'un mois pour l'écran : premier tableau du mail.
export function resume(mois) {
  const t = mois.tableaux[0] || {};
  return { mois: mois.mois, to: t.TO?.n ?? null, toN1: t.TO?.n1 ?? null, ca: t.CA?.n ?? null, caN1: t.CA?.n1 ?? null,
    pm: t.PM?.n ?? null, nuitees: t.Nuitées?.n ?? null, revpar: t.RevPAR?.n ?? null, pickupTO: t.TO?.pickup ?? null };
}
