// node --test site/tests  : lecture d'un compte rendu Xperteo (chiffres inventés, structure identique aux vrais mails).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { lireTexte, lireLignes, resume } from '../js/xperteo.js';

const tableau = (n, to, ca, pm, rp) => ['N', 'Pick-up vs S-1', 'vs YOY N-1', 'vs N-1',
  'Nuitées', ...n, 'TO', ...to, 'CA', ...ca, 'PM', ...pm, 'RevPAR', ...rp];

const MAIL = [
  'Préconisations Résidence Le Belleville - 27/11/2026', 'Bonjour à tous,', 'Veuillez trouver la préconisation du jour :',
  'CUMUL 2026', 'NOVEMBRE',
  ...tableau(['400', '20', '-80', '-90'], ['70%', '4%', '-14%', '-16%'], ['50000', '1700', '-16000', '-16600'], ['125', '-2', '-11', '-8'], ['90', '3', '-27', '-28']),
  ...tableau(['410', '5', '-79', '-91'], ['71%', '1%', '-13%', '-15%'], ['51000', '269', '-15814', '-16346'], ['124', '-1', '-11', '-9'], ['91', '0', '-26', '-27']),
  'Les mouvements sont plus limités.', 'Limitons les baisses.', 'Recommandations :', 'Pas de modification.',
  'DÉCEMBRE',
  ...tableau(['200', '-14', '-190', '-304'], ['35%', '-2%', '-31%', '-49%'], ['34995', '-5169', '-30471', '-45399'], ['161', '-13', '0', '7'], ['56', '-8', '-49', '-73']),
  'Reprise des réservations.', 'Recommandations :', 'Baisse en BAR6 du 3 au 4/01', 'Hausse en BAR2 du 15 au 16/01',
  'Cordialement,', 'Charles',
];

test('date, mois, deux tableaux, analyse et recommandations', () => {
  const r = lireLignes(MAIL);
  assert.equal(r.date, '2026-11-27');
  assert.deepEqual(r.mois.map((m) => m.mois), ['Novembre', 'Décembre']);
  const nov = r.mois[0];
  assert.equal(nov.tableaux.length, 2);
  assert.deepEqual(nov.tableaux[0].TO, { n: 70, pickup: 4, yoy: -14, n1: -16 });
  assert.equal(nov.tableaux[1].CA.n, 51000);
  assert.equal(nov.analyse, 'Les mouvements sont plus limités. Limitons les baisses.');
  assert.deepEqual(nov.recommandations, ['Pas de modification.']);
  assert.deepEqual(r.mois[1].recommandations, ['Baisse en BAR6 du 3 au 4/01', 'Hausse en BAR2 du 15 au 16/01']);
});

test('résumé : premier tableau', () => {
  const s = resume(lireLignes(MAIL).mois[1]);
  assert.equal(s.to, 35); assert.equal(s.ca, 34995); assert.equal(s.pm, 161); assert.equal(s.toN1, -49);
});

test('texte avec tabulations (copie de tableau)', () => {
  const r = lireTexte('NOVEMBRE\n\tN\tPick-up vs S-1\tvs YOY N-1\tvs N-1\nNuitées\t441\t21\t-83\t-96\nTO\t74 %\t4%\t-14%\t-16%\nCA\t55 690\t1786\t-16047\t-16615\nPM\t126\t-2\t-11\t-8\nRevPAR\t93\t3\t-27\t-28\n');
  assert.equal(r.mois[0].tableaux[0].CA.n, 55690);
  assert.equal(r.mois[0].tableaux[0].TO.n, 74);
});

test('texte sans compte rendu : aucun mois', () => {
  assert.deepEqual(lireTexte('Bonjour, rien à voir').mois, []);
});
