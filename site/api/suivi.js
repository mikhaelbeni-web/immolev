// Suivi hebdomadaire Mikhael / Sacha : une fiche par semaine (lundi), décisions suivies d'une semaine à l'autre.
//
// Accès : session de l'espace client (cookie oz_session posé par middleware.js), réservée aux identifiants listés
// dans la variable Vercel SUIVI_COMPTES (ex. « mikhael,sacha »). Un programme (agent Immolev, tâche programmée)
// peut écrire avec l'en-tête x-suivi-cle = SUIVI_CLE.
// Stockage : Redis Upstash (intégration Vercel), variables KV_REST_API_URL / KV_REST_API_TOKEN
// (ou UPSTASH_REDIS_REST_URL / UPSTASH_REDIS_REST_TOKEN).
// PriceLabs : variable PRICELABS_API_KEY (Compte PriceLabs > Account Settings > API Details).
//
//   GET  /api/suivi?semaine=AAAA-MM-JJ   fiche de la semaine + semaine précédente + historique + décisions
//   GET  /api/suivi?pricelabs=1          taux d'occupation lus dans PriceLabs pour Villiers et Lantiez
//   POST /api/suivi  {action:"section", semaine, section, valeur}
//   POST /api/suivi  {action:"decision", semaine, texte, qui, echeance}
//   POST /api/suivi  {action:"statut", id, statut}
//   POST /api/suivi  {action:"residences", residences:[…]}
import { createHash, createHmac, timingSafeEqual } from 'node:crypto';

const COOKIE = 'oz_session';
const SECTIONS = new Set(['xperteo', 'pricelabs', 'serrures', 'notes', 'commentaire']);
const STATUTS = new Set(['a_faire', 'fait', 'abandonne']);
const RESIDENCES = ['Résidence Le Belleville', 'Villiers', 'Lantiez'];
const MAX_OCTETS = 300 * 1024;

const egal = (a, b) => typeof a === 'string' && typeof b === 'string' && a.length === b.length && timingSafeEqual(Buffer.from(a), Buffer.from(b));
const comptes = () => Object.fromEntries((process.env.IMMOLEV_COMPTES || '').replace(/["'\s]/g, '').split(';').filter(Boolean)
  .map((c) => { const i = c.indexOf(':'); return [c.slice(0, i).toLowerCase(), c.slice(i + 1).toLowerCase()]; }));
const autorises = () => new Set((process.env.SUIVI_COMPTES || '').toLowerCase().split(/[,;\s]+/).filter(Boolean));

// Même signature que middleware.js (HMAC-SHA256 de « id.fin.empreinte »).
function session(req) {
  const brut = String(req.headers.cookie || '').split(/;\s*/).find((c) => c.startsWith(COOKIE + '='));
  if (!brut) return null;
  const [idc, fin, sig] = brut.slice(COOKIE.length + 1).split('.');
  let id = '';
  try { id = decodeURIComponent(idc || ''); } catch (e) { return null; }
  const h = comptes()[id];
  if (!id || !h || !(Number(fin) > Date.now() / 1000)) return null;
  const cle = process.env.IMMOLEV_SECRET || 'oz:' + (process.env.IMMOLEV_COMPTES || '');
  return egal(sig, createHmac('sha256', cle).update(`${id}.${fin}.${h}`).digest('hex')) ? id : null;
}

function qui(req) {
  const cle = process.env.SUIVI_CLE;
  if (cle && egal(String(req.headers['x-suivi-cle'] || ''), cle)) return 'agent';
  const id = session(req);
  if (!id) return { code: 401, message: 'Session expirée : reconnectez-vous.' };
  if (!autorises().has(id)) return { code: 403, message: "Ce compte n'a pas accès au suivi. Ajoutez-le à SUIVI_COMPTES dans Vercel." };
  return id;
}

// ---------- Stockage Redis (API REST Upstash) ----------
const REDIS_URL = () => process.env.KV_REST_API_URL || process.env.UPSTASH_REDIS_REST_URL;
const REDIS_JETON = () => process.env.KV_REST_API_TOKEN || process.env.UPSTASH_REDIS_REST_TOKEN;

async function redis(...commande) {
  const r = await fetch(REDIS_URL(), { method: 'POST', headers: { Authorization: `Bearer ${REDIS_JETON()}`, 'Content-Type': 'application/json' }, body: JSON.stringify(commande) });
  const j = await r.json().catch(() => ({}));
  if (!r.ok || j.error) throw new Error(`Stockage indisponible (${j.error || r.status}).`);
  return j.result;
}
const lireJson = (t, defaut) => { try { return t ? JSON.parse(t) : defaut; } catch (e) { return defaut; } };
const cleSemaine = (s) => `suivi:semaine:${s}`;

// Lundi de la semaine d'une date AAAA-MM-JJ (calcul en UTC pour éviter les décalages d'heure d'été).
export function lundi(texte) {
  const d = /^\d{4}-\d{2}-\d{2}$/.test(texte || '') ? new Date(texte + 'T12:00:00Z') : new Date();
  d.setUTCDate(d.getUTCDate() - ((d.getUTCDay() + 6) % 7));
  return d.toISOString().slice(0, 10);
}

async function semaines() {
  const liste = (await redis('SMEMBERS', 'suivi:semaines')) || [];
  return liste.sort().reverse();
}

async function fiches(liste) {
  if (!liste.length) return {};
  const brut = await redis('MGET', ...liste.map(cleSemaine));
  return Object.fromEntries(liste.map((s, i) => [s, lireJson(brut[i], {})]));
}

// Résumé d'une semaine pour l'historique : de quoi comparer d'un coup d'œil.
function resume(s, f) {
  const x = f.xperteo?.valeur;
  const premier = x?.mois?.[0];
  const t = premier?.tableaux?.[0] || {};
  const pl = f.pricelabs?.valeur || {};
  return {
    semaine: s,
    xperteo: premier ? { date: x.date || null, mois: premier.mois, to: t.TO?.n ?? null, ca: t.CA?.n ?? null, pm: t.PM?.n ?? null } : null,
    villiers: pl.Villiers?.to7 ?? null, lantiez: pl.Lantiez?.to7 ?? null,
    serrures: f.serrures?.valeur?.fait ?? null, anomalies: f.serrures?.valeur?.anomalies ?? null,
  };
}

// ---------- PriceLabs ----------
// Champs d'occupation : la documentation n'était pas consultable au moment de l'écriture, on lit donc tous les champs
// numériques dont le nom évoque l'occupation, le prix ou le revenu, et on les renvoie avec leur nom d'origine.
const CHAMP_UTILE = /occ|adr|revenue|revpar|booked|price/i;
async function pricelabs() {
  const cle = process.env.PRICELABS_API_KEY;
  if (!cle) return { configure: false };
  const r = await fetch('https://api.pricelabs.co/v1/listings', { headers: { 'X-API-Key': cle, Accept: 'application/json' } });
  if (!r.ok) return { configure: true, erreur: `PriceLabs a répondu ${r.status}${r.status === 401 || r.status === 403 ? ' : clé refusée' : ''}.` };
  const j = await r.json();
  const annonces = (Array.isArray(j) ? j : j.listings || j.data || []).map((a) => ({
    id: a.id, nom: a.name || a.listing_name || a.title || String(a.id), pms: a.pms,
    champs: Object.fromEntries(Object.entries(a).filter(([k, v]) => CHAMP_UTILE.test(k) && (typeof v === 'number' || /^-?\d+(\.\d+)?%?$/.test(String(v))))),
  }));
  const groupe = (mot) => annonces.filter((a) => a.nom.toLowerCase().includes(mot));
  return { configure: true, Villiers: groupe('villiers'), Lantiez: groupe('lantiez'), autres: annonces.length };
}

// ---------- HTTP ----------
function repondre(res, code, corps) {
  res.statusCode = code;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.setHeader('Cache-Control', 'no-store');
  res.end(JSON.stringify(corps));
}

async function corps(req) {
  if (req.body && typeof req.body === 'object') return req.body;
  const blocs = []; let total = 0;
  for await (const b of req) { total += b.length; if (total > MAX_OCTETS) return null; blocs.push(b); }
  return lireJson(Buffer.concat(blocs).toString('utf8'), {});
}

const texte = (v, max = 2000) => String(v ?? '').replace(/\s+/g, ' ').trim().slice(0, max);

export default async function handler(req, res) {
  const id = qui(req);
  if (typeof id !== 'string') return repondre(res, id.code, { erreur: id.message });
  if (!REDIS_URL() || !REDIS_JETON()) return repondre(res, 503, { erreur: "Le stockage n'est pas encore branché : créez une base Upstash Redis dans Vercel (Storage) et reliez-la au projet immolev." });
  const url = new URL(req.url, 'http://x');

  try {
    if (req.method === 'GET' && url.searchParams.get('pricelabs')) return repondre(res, 200, await pricelabs());

    if (req.method === 'GET') {
      const s = lundi(url.searchParams.get('semaine'));
      const liste = await semaines();
      const toutes = await fiches(liste);
      const avant = liste.find((x) => x < s) || null;
      const [decisions, config] = await Promise.all([redis('GET', 'suivi:decisions'), redis('GET', 'suivi:config')]);
      return repondre(res, 200, {
        moi: id, semaine: s, fiche: toutes[s] || {}, precedente: avant ? { semaine: avant, fiche: toutes[avant] } : null,
        historique: liste.map((x) => resume(x, toutes[x])),
        decisions: lireJson(decisions, []),
        residences: lireJson(config, {}).residences || RESIDENCES,
        pricelabs: !!process.env.PRICELABS_API_KEY,
      });
    }

    if (req.method !== 'POST') return repondre(res, 405, { erreur: 'Méthode non prise en charge.' });
    const b = await corps(req);
    if (!b) return repondre(res, 413, { erreur: 'Données trop volumineuses.' });
    const le = new Date().toISOString();

    if (b.action === 'section') {
      if (!SECTIONS.has(b.section)) return repondre(res, 400, { erreur: 'Rubrique inconnue.' });
      const s = lundi(b.semaine);
      const fiche = lireJson(await redis('GET', cleSemaine(s)), {});
      fiche[b.section] = { valeur: b.valeur ?? null, par: id, le };
      await redis('SET', cleSemaine(s), JSON.stringify(fiche));
      await redis('SADD', 'suivi:semaines', s);
      return repondre(res, 200, { ok: true, semaine: s, section: fiche[b.section] });
    }

    if (b.action === 'decision' || b.action === 'statut') {
      const decisions = lireJson(await redis('GET', 'suivi:decisions'), []);
      if (b.action === 'decision') {
        const t = texte(b.texte, 500);
        if (!t) return repondre(res, 400, { erreur: 'Écrivez la décision avant de l’ajouter.' });
        const s = lundi(b.semaine);
        decisions.push({ id: `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`, semaine: s, texte: t,
          qui: texte(b.qui, 40), echeance: /^\d{4}-\d{2}-\d{2}$/.test(b.echeance || '') ? b.echeance : '', statut: 'a_faire', par: id, le, journal: [] });
        await redis('SADD', 'suivi:semaines', s);
      } else {
        const d = decisions.find((x) => x.id === b.id);
        if (!d || !STATUTS.has(b.statut)) return repondre(res, 400, { erreur: 'Décision ou statut inconnu.' });
        d.journal.push({ de: d.statut, vers: b.statut, par: id, le, semaine: lundi() });
        d.statut = b.statut;
      }
      await redis('SET', 'suivi:decisions', JSON.stringify(decisions));
      return repondre(res, 200, { ok: true, decisions });
    }

    if (b.action === 'residences') {
      const r = (Array.isArray(b.residences) ? b.residences : []).map((x) => texte(x, 60)).filter(Boolean).slice(0, 20);
      if (!r.length) return repondre(res, 400, { erreur: 'Gardez au moins une résidence.' });
      await redis('SET', 'suivi:config', JSON.stringify({ residences: r }));
      return repondre(res, 200, { ok: true, residences: r });
    }

    return repondre(res, 400, { erreur: 'Action inconnue.' });
  } catch (e) {
    return repondre(res, 502, { erreur: e.message || 'Erreur du serveur.' });
  }
}

// Pour les tests : empreinte d'un compte comme dans IMMOLEV_COMPTES.
export const empreinte = (id, mdp) => createHash('sha256').update(`${id}:${mdp}`).digest('hex');
