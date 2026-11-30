// node --test site/tests : calcul du lundi de la semaine (clé de chaque fiche de suivi).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { lundi } from '../api/suivi.js';

test('toute date renvoie le lundi de sa semaine', () => {
  assert.equal(lundi('2026-11-30'), '2026-11-30');  // lundi
  assert.equal(lundi('2026-12-06'), '2026-11-30');  // dimanche
  assert.equal(lundi('2026-12-02'), '2026-11-30');  // mercredi
  assert.equal(lundi('2027-01-01'), '2026-12-28');  // changement d'année
  assert.equal(lundi('2026-03-29'), '2026-03-23');  // passage à l'heure d'été
});

test('date absente ou invalide : semaine en cours', () => {
  assert.match(lundi('n importe quoi'), /^\d{4}-\d{2}-\d{2}$/);
  assert.equal(new Date(lundi() + 'T12:00:00Z').getUTCDay(), 1);
});
