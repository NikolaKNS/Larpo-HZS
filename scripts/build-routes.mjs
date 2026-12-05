/**
 * Traces the published 39th Belgrade Marathon 2026 street list onto OSM ways
 * and fills gaps with the public OSRM demo router. Writes shared/route.json.
 *
 * The organizer has not published a GPX. Distances are measured on this trace
 * and will not match 42.195 / 21.0975 / 10.000 exactly.
 */
import { mkdir, readFile, writeFile } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const cacheDir = path.join(root, "scripts", ".cache");
const outFile = path.join(root, "shared", "route.json");

const UA = "LarpoEducational/1.0 (FONIS hackathon student project)";
const OSRM = process.env.OSRM_URL ?? "https://router.project-osrm.org";

const STREETS = {
  makedonska: { re: /^(Makedonska|Македонска)$/i },
  svetogorska: { re: /^(Svetogorska|Светогорска)$/i },
  takovska: { re: /^(Takovska|Таковска)$/i },
  marta: { re: /27\.?\s*(marta|марта)|Двадесет седмог марта/i },
  kraljice: { re: /Kraljice Marije|Краљице Марије/i },
  bka: { re: /kralja Aleksandra|краља Александра/i },
  ruzveltova: { re: /Ruzveltova|Рузвелтова|Rooseveltova/i },
  beogradska: { re: /^(Beogradska|Београдска)$/i },
  nemanjina: { re: /^(Nemanjina|Немањина)$/i },
  karadjordjeva: { re: /Karađorđeva|Карађорђева|Karadjordjeva/i },
  zemunski: { re: /Zemunski put|Земунски пут/i },
  vilson: { re: /Vilson|Wilson|Вилсон/i },
  misica: { re: /vojvode Mišića|војводе Мишића/i },
  ada: { re: /Most na Adi|Мост на Ади|Ада Циганлија/i },
  heroja: { re: /heroja sa Košara|хероја са Кошара/i },
  crvene: { re: /Crvene armije|Црвене армије/i },
  stanojevica: { re: /Stanojević|Станојевић/i },
  omladinskih: { re: /Omladinskih brigada|Омладинских бригада/i },
  djindjica: { re: /Đinđić|Ђинђић|Djindjic/i },
  pupina: { re: /Mihajla Pupina|Михајла Пупина/i },
  usce: { re: /Ušće|Ушће/i },
  tesle: { re: /Nikole Tesle|Николе Тесле/i },
  rudara: { re: /Aleksinačkih rudara|Алексиначких рудара/i },
  kenedi: { re: /Kenedi|Кенеди|Kennedy/i },
  glavna: {
    re: /^(Glavna|Главна)$/i,
    bbox: { south: 44.83, north: 44.88, west: 20.36, east: 20.44 },
  },
  bezanijska: { re: /Bežanijska|Бежанијска/i },
  vrtlarska: { re: /Vrtlarska|Вртларска/i },
  oktobra: { re: /22\.?\s*(oktobra|октобра)|Двадесет другог октобра/i },
  dubceka: { re: /Dubček|Дубчек|Dubceka/i },
  pariske: { re: /Pariske komune|Париске комуне/i },
  narodnih: { re: /Narodnih heroja|Народних хероја/i },
  milankovica: { re: /Milanković|Миланковић/i },
  tosin: { re: /Tošin bunar|Тошин бунар|Тошиног бунара/i },
  zemunska: { re: /^(Zemunska|Земунска)$/i },
  vojvodjanska: { re: /Vojvođanska|Војвођанска/i },
  nehruova: { re: /Nehruova|Нехруова/i },
  japanska: { re: /^(Japanska|Јапанска)$/i },
  gandijeva: { re: /Gandijeva|Гандијева/i },
  gagarina: { re: /Gagarina|Гагарина/i },
  milentija: { re: /Milentija Popovića|Милентија Поповића/i },
  poplukina: { re: /Pop Lukina|Поп Лукина/i },
  principa: { re: /Gavrila Principa|Гаврила Принципа/i },
  koce: { re: /Koče Popovića|Коче Поповића|Koce Popovica/i },
  bojovic: { re: /vojvode Bojovića|војводе Бојовића/i },
  dusana: { re: /Cara Dušana|Цара Душана/i },
  vasington: { re: /Vašington|Вашингтон|Washington/i },
  despota: { re: /despota Stefana|деспота Стефана/i },
  jugovica: { re: /Jugović|Југовић/i },
  kraljevica: { re: /Kraljevića Marka|Краљевића Марка/i },
  cetinjska: { re: /^(Cetinjska|Цетињска)$/i },
  klemenso: { re: /Klemenso|Клеменсо|Клемансо|Clemenceau/i },
  brankov: { re: /Brankov most|Бранков мост|Бранкова/i },
};

const MARATHON = [
  "makedonska", "svetogorska", "takovska", "marta", "kraljice", "bka", "beogradska", "nemanjina",
  "karadjordjeva", "zemunski", "vilson", "misica", "ada", "heroja", "crvene", "stanojevica",
  "omladinskih", "djindjica", "omladinskih", "pupina", "usce", "tesle", "rudara", "pupina",
  "kenedi", "tesle", "karadjordjeva", "glavna", "bezanijska", "vrtlarska", "oktobra", "dubceka",
  "pupina", "pariske", "narodnih", "milankovica", "omladinskih", "heroja", "tosin", "zemunska",
  "vojvodjanska", "nehruova", "japanska", "gandijeva", "gagarina", "omladinskih", "stanojevica",
  "milankovica", "milentija", "pupina", "brankov", "poplukina", "principa", "koce",
  "karadjordjeva", "bojovic", "dusana", "vasington", "despota", "jugovica", "makedonska",
];

const HALF = [
  "makedonska", "svetogorska", "takovska", "marta", "kraljice", "ruzveltova", "bka", "beogradska",
  "nemanjina", "karadjordjeva", "zemunski", "vilson", "misica", "ada", "heroja", "omladinskih",
  "djindjica", "pupina", "brankov", "poplukina", "principa", "kraljevica", "karadjordjeva",
  "bojovic", "dusana", "vasington", "cetinjska", "despota", "jugovica", "makedonska",
];

const TEN_K = [
  "makedonska", "svetogorska", "takovska", "marta", "kraljice", "bka", "beogradska", "nemanjina",
  "karadjordjeva", "bojovic", "dusana", "klemenso", "vasington", "cetinjska", "despota",
  "jugovica", "makedonska",
];

function haversine(a, b) {
  const R = 6371000;
  const φ1 = (a.lat * Math.PI) / 180;
  const φ2 = (b.lat * Math.PI) / 180;
  const Δφ = ((b.lat - a.lat) * Math.PI) / 180;
  const Δλ = ((b.lng - a.lng) * Math.PI) / 180;
  const s = Math.sin(Δφ / 2) ** 2 + Math.cos(φ1) * Math.cos(φ2) * Math.sin(Δλ / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(s)));
}

function pathLength(points) {
  let n = 0;
  for (let i = 1; i < points.length; i++) n += haversine(points[i - 1], points[i]);
  return n;
}

function keyOf(lat, lon) {
  return `${lat.toFixed(5)},${lon.toFixed(5)}`;
}

class Heap {
  constructor() {
    this.a = [];
  }
  push(pri, val) {
    const a = this.a;
    a.push({ pri, val });
    let i = a.length - 1;
    while (i > 0) {
      const p = (i - 1) >> 1;
      if (a[p].pri <= a[i].pri) break;
      [a[p], a[i]] = [a[i], a[p]];
      i = p;
    }
  }
  pop() {
    const a = this.a;
    const top = a[0];
    const last = a.pop();
    if (a.length && last) {
      a[0] = last;
      let i = 0;
      for (;;) {
        const l = i * 2 + 1;
        const r = l + 1;
        let s = i;
        if (l < a.length && a[l].pri < a[s].pri) s = l;
        if (r < a.length && a[r].pri < a[s].pri) s = r;
        if (s === i) break;
        [a[s], a[i]] = [a[i], a[s]];
        i = s;
      }
    }
    return top;
  }
  get size() {
    return this.a.length;
  }
}

function inBbox(lat, lon, bbox) {
  if (!bbox) return true;
  return lat >= bbox.south && lat <= bbox.north && lon >= bbox.west && lon <= bbox.east;
}

function wayCenter(way) {
  const g = way.geometry;
  const mid = g[Math.floor(g.length / 2)];
  return mid;
}

function buildGraph(ways) {
  const nodes = new Map();
  const adj = new Map();
  const add = (lat, lon) => {
    const k = keyOf(lat, lon);
    if (!nodes.has(k)) nodes.set(k, { lat, lng: lon, k });
    if (!adj.has(k)) adj.set(k, []);
    return k;
  };
  const link = (a, b, w) => {
    adj.get(a).push({ to: b, w });
    adj.get(b).push({ to: a, w });
  };
  for (const way of ways) {
    let prev = null;
    for (const p of way.geometry) {
      const k = add(p.lat, p.lon);
      if (prev && prev !== k) {
        const w = haversine(nodes.get(prev), nodes.get(k));
        if (w > 0.4) link(prev, k, w);
      }
      prev = k;
    }
  }
  const arr = [...nodes.values()];
  const buckets = new Map();
  const cell = 0.0008;
  for (const n of arr) {
    const bk = `${Math.floor(n.lat / cell)}:${Math.floor(n.lon / cell)}`;
    if (!buckets.has(bk)) buckets.set(bk, []);
    buckets.get(bk).push(n);
  }
  for (const n of arr) {
    const cy = Math.floor(n.lat / cell);
    const cx = Math.floor(n.lon / cell);
    for (let dy = -1; dy <= 1; dy++) {
      for (let dx = -1; dx <= 1; dx++) {
        const list = buckets.get(`${cy + dy}:${cx + dx}`) ?? [];
        for (const o of list) {
          if (o.k <= n.k) continue;
          const d = haversine(n, o);
          if (d > 0 && d < 40) link(n.k, o.k, d);
        }
      }
    }
  }
  return { nodes, adj };
}

function nearestNode(graph, point) {
  let best = null;
  let bestD = Infinity;
  for (const n of graph.nodes.values()) {
    const d = haversine(n, point);
    if (d < bestD) {
      bestD = d;
      best = n;
    }
  }
  return best ? { node: best, distance: bestD } : null;
}

function shortest(graph, startK, goalK) {
  if (startK === goalK) return [graph.nodes.get(startK)];
  const dist = new Map([[startK, 0]]);
  const prev = new Map();
  const heap = new Heap();
  heap.push(0, startK);
  while (heap.size) {
    const item = heap.pop();
    if (!item || item.pri !== dist.get(item.val)) continue;
    if (item.val === goalK) break;
    for (const e of graph.adj.get(item.val) ?? []) {
      const nd = item.pri + e.w;
      if (nd < (dist.get(e.to) ?? Infinity)) {
        dist.set(e.to, nd);
        prev.set(e.to, item.val);
        heap.push(nd, e.to);
      }
    }
  }
  if (!prev.has(goalK)) return null;
  const keys = [goalK];
  let cur = goalK;
  while (cur !== startK) {
    cur = prev.get(cur);
    if (!cur) return null;
    keys.push(cur);
  }
  keys.reverse();
  return keys.map((k) => graph.nodes.get(k));
}

function pointAtDistance(graph, startK, distanceM) {
  const dist = new Map([[startK, 0]]);
  const heap = new Heap();
  heap.push(0, startK);
  let far = graph.nodes.get(startK);
  while (heap.size) {
    const item = heap.pop();
    if (!item || item.pri !== dist.get(item.val)) continue;
    if (item.pri >= distanceM) return shortest(graph, startK, item.val);
    far = graph.nodes.get(item.val);
    for (const e of graph.adj.get(item.val) ?? []) {
      const nd = item.pri + e.w;
      if (nd < (dist.get(e.to) ?? Infinity)) {
        dist.set(e.to, nd);
        heap.push(nd, e.to);
      }
    }
  }
  return far ? shortest(graph, startK, far.k) : null;
}

async function loadWays() {
  await mkdir(cacheDir, { recursive: true });
  const cache = path.join(cacheDir, "overpass.json");
  try {
    const raw = await readFile(cache, "utf8");
    const json = JSON.parse(raw);
    if (json.elements?.length) {
      console.log(`Overpass cache: ${json.elements.length} ways`);
      return json.elements;
    }
  } catch {
    /* fetch */
  }
  const nameRe =
    "Makedonska|Македонска|Svetogorska|Светогорска|Takovska|Таковска|marta|марта|Marije|Марије|Aleksandra|Александра|Ruzvelt|Рузвелт|Beogradska|Београдска|Nemanjina|Немањина|Karađorđeva|Карађорђева|Karadjordjeva|Zemunski|Земунски|Vilson|Wilson|Вилсон|Mišića|Мишића|Ada|Ади|Košara|Кошара|armije|армије|Stanojević|Станојевић|Omladinskih|Омладинских|Đinđić|Ђинђић|Pupina|Пупина|Ušće|Ушће|Tesle|Тесле|rudara|рудара|Kenedi|Кенеди|Kennedy|Glavna|Главна|Bežanijska|Бежанијска|Vrtlarska|Вртларска|oktobra|октобра|Dubč|Дубч|Pariske|Париске|heroja|хероја|Milanković|Миланковић|Tošin|Тошиног|Zemunska|Земунска|Vojvođanska|Војвођанска|Nehru|Нехру|Japanska|Јапанска|Gandij|Гандиј|Gagarin|Гагарин|Milentij|Милентиј|Lukina|Лукина|Principa|Принципа|Popovića|Поповића|Bojović|Бојовић|Dušana|Душана|Vašington|Вашингтон|Washington|Stefana|Стефана|Jugović|Југовић|Marka|Марка|Cetinjska|Цетињска|Klemenso|Клеменсо|Brankov|Бранков";
  const query = `
    [out:json][timeout:180];
    way["highway"]["name"~"${nameRe}"](44.72,20.28,44.90,20.62);
    out geom tags;
  `;
  const endpoints = [
    "https://overpass.openstreetmap.fr/api/interpreter",
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
  ];
  let lastErr;
  for (const endpoint of endpoints) {
    try {
      console.log(`Querying ${endpoint} ...`);
      const res = await fetch(endpoint, {
        method: "POST",
        headers: { "User-Agent": UA, "Content-Type": "application/x-www-form-urlencoded" },
        body: `data=${encodeURIComponent(query)}`,
        signal: AbortSignal.timeout(180000),
      });
      const text = await res.text();
      if (!res.ok) throw new Error(`${endpoint} ${res.status} ${text.slice(0, 180)}`);
      if (!text.trim().startsWith("{")) throw new Error(`${endpoint} non-json ${text.slice(0, 180)}`);
      const json = JSON.parse(text);
      if (!json.elements?.length) throw new Error(`empty overpass response ${json.remark ?? ""}`);
      await writeFile(cache, JSON.stringify(json));
      console.log(`Overpass ways: ${json.elements.length}`);
      return json.elements;
    } catch (err) {
      lastErr = err;
      console.warn(String(err));
    }
  }
  throw lastErr;
}

async function geocode(q) {
  const url = `https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=${encodeURIComponent(q)}`;
  const res = await fetch(url, { headers: { "User-Agent": UA }, signal: AbortSignal.timeout(20000) });
  if (!res.ok) return null;
  const data = await res.json();
  if (!data[0]) return null;
  return { lat: Number(data[0].lat), lng: Number(data[0].lon), label: data[0].display_name };
}

async function loadLandmarks() {
  const cache = path.join(cacheDir, "landmarks.json");
  try {
    return JSON.parse(await readFile(cache, "utf8"));
  } catch {
    /* fetch */
  }
  const queries = {
    trg: "Trg Republike, Beograd",
    savski: "Savski trg, Beograd",
    ada: "Most na Adi, Beograd",
    usce: "Park Ušće, Novi Beograd",
    brankov: "Brankov most, Beograd",
    slavija: "Trg Slavija, Beograd",
    sajam: "Beogradski sajam, Beograd",
    kalemegdan: "Kalemegdan, Beograd",
    tasmajdan: "Tašmajdan, Beograd",
    palata: "Palata Srbije, Novi Beograd",
    zemun: "Glavna ulica, Zemun, Beograd",
    voda: "Beograd na vodi, Beograd",
    hotelMoskva: "Hotel Moskva, Terazije, Beograd",
  };
  const out = {};
  for (const [id, q] of Object.entries(queries)) {
    const hit = await geocode(q);
    console.log(id, hit ? `${hit.lat.toFixed(5)}, ${hit.lng.toFixed(5)}` : "MISS", q);
    if (hit) out[id] = { lat: hit.lat, lng: hit.lng };
    await new Promise((r) => setTimeout(r, 1100));
  }
  await writeFile(cache, JSON.stringify(out, null, 2));
  return out;
}

async function osrmLeg(from, to) {
  const url = `${OSRM}/route/v1/driving/${from.lng},${from.lat};${to.lng},${to.lat}?overview=full&geometries=geojson&continue_straight=false`;
  const res = await fetch(url, { headers: { "User-Agent": UA }, signal: AbortSignal.timeout(20000) });
  if (!res.ok) return null;
  const json = await res.json();
  const coords = json.routes?.[0]?.geometry?.coordinates;
  if (!coords?.length) return null;
  return coords.map(([lng, lat]) => ({ lat, lng }));
}

function append(line, pts) {
  for (const p of pts) {
    const last = line[line.length - 1];
    if (!last || haversine(last, p) > 2) line.push({ lat: p.lat, lng: p.lng });
  }
}

function meetingNodes(fromGraph, toGraph, maxGap = 55) {
  const cell = 0.001;
  const buckets = new Map();
  for (const node of toGraph.nodes.values()) {
    const key = `${Math.floor(node.lat / cell)}:${Math.floor(node.lng / cell)}`;
    if (!buckets.has(key)) buckets.set(key, []);
    buckets.get(key).push(node);
  }
  const found = [];
  for (const node of fromGraph.nodes.values()) {
    const cy = Math.floor(node.lat / cell);
    const cx = Math.floor(node.lng / cell);
    let gap = Infinity;
    for (let dy = -1; dy <= 1; dy++) {
      for (let dx = -1; dx <= 1; dx++) {
        for (const other of buckets.get(`${cy + dy}:${cx + dx}`) ?? []) {
          gap = Math.min(gap, haversine(node, other));
        }
      }
    }
    if (gap <= maxGap) found.push(node);
  }
  const kept = [];
  for (const node of found) {
    if (!kept.some((other) => haversine(other, node) < 45)) kept.push(node);
  }
  return kept;
}

function pathBetween(graph, startK, goalK, maxMeters) {
  const path = shortest(graph, startK, goalK);
  if (!path) return null;
  const meters = pathLength(path);
  if (meters > maxMeters) return null;
  return { path, meters };
}

/** Join two points only when the road leg is almost as short as the straight line. */
async function snap(line, from, to, notes, label) {
  const straight = haversine(from, to);
  if (straight < 20) return to;
  if (straight > 450) {
    notes.push(`${label}: gap ${Math.round(straight)}m left open`);
    return from;
  }
  const leg = await osrmLeg(from, to);
  const walked = leg ? pathLength(leg) : Infinity;
  if (leg && walked < 550 && walked < straight * 1.8) {
    append(line, leg);
    notes.push(`${label}: snap ${Math.round(walked)}m`);
    return to;
  }
  notes.push(`${label}: snap rejected ${Math.round(walked)}m`);
  return from;
}

async function traceCourse(sequence, graphs, anchor) {
  const line = [];
  let cursor = { ...anchor };
  const notes = [];
  append(line, [cursor]);
  for (let i = 0; i < sequence.length; i++) {
    const id = sequence[i];
    const graph = graphs.get(id);
    const nextId = sequence[i + 1];
    const nextGraph = nextId && graphs.get(nextId)?.nodes.size ? graphs.get(nextId) : null;
    if (!graph || graph.nodes.size === 0) {
      const hop = nextGraph ? nearestNode(nextGraph, cursor) : null;
      if (hop) cursor = await snap(line, cursor, hop.node, notes, `${id} missing`);
      else notes.push(`${id}: no ways`);
      continue;
    }
    const start = nearestNode(graph, cursor);
    if (!start) {
      notes.push(`${id}: empty`);
      continue;
    }
    if (start.distance > 30 && start.distance <= 160) {
      append(line, [start.node]);
    } else if (start.distance > 160) {
      const leg = await osrmLeg(cursor, start.node);
      const walked = leg ? pathLength(leg) : Infinity;
      if (leg && walked < 2200 && walked < start.distance * 1.45 + 120) {
        append(line, leg);
        notes.push(`${id}: join ${Math.round(walked)}m`);
      } else if (start.distance < 700) {
        append(line, [start.node]);
        notes.push(`${id}: chord ${Math.round(start.distance)}m`);
      } else {
        notes.push(`${id}: stopped, ${Math.round(start.distance)}m off the street`);
        continue;
      }
    }
    cursor = { lat: start.node.lat, lng: start.node.lng };
    const goals = nextGraph
      ? meetingNodes(graph, nextGraph)
      : [nearestNode(graph, anchor)?.node].filter(Boolean);
    let best = null;
    for (const goal of goals) {
      const candidate = pathBetween(graph, start.node.k, goal.k, 3800);
      if (!candidate || candidate.meters < 35) continue;
      if (!best || candidate.meters < best.meters) best = { ...candidate, goal };
    }
    if (!best) {
      notes.push(`${id}: no forward piece`);
      continue;
    }
    append(line, best.path);
    cursor = { lat: best.goal.lat, lng: best.goal.lng };
    notes.push(`${id}: ${(best.meters / 1000).toFixed(2)} km`);
  }
  if (haversine(cursor, anchor) > 40 && haversine(cursor, anchor) < 500) {
    cursor = await snap(line, cursor, anchor, notes, "finish");
  }
  if (haversine(cursor, anchor) <= 80) append(line, [anchor]);
  else notes.push(`finish still ${Math.round(haversine(cursor, anchor))}m from Trg Republike`);
  return { line, notes, km: pathLength(line) / 1000 };
}

function trimSpikes(points) {
  let current = points.slice();
  let changed = true;
  while (changed && current.length > 2) {
    changed = false;
    const next = [current[0]];
    for (let i = 1; i < current.length - 1; i++) {
      const ab = haversine(current[i - 1], current[i]);
      const bc = haversine(current[i], current[i + 1]);
      const ac = haversine(current[i - 1], current[i + 1]);
      if (ab + bc > 140 && ac > 1 && ab + bc > ac * 2.4) {
        changed = true;
        continue;
      }
      next.push(current[i]);
    }
    next.push(current[current.length - 1]);
    current = next;
  }
  return current;
}

function simplify(points, toleranceM) {
  if (points.length < 3) return points;
  const keep = new Array(points.length).fill(false);
  keep[0] = keep[points.length - 1] = true;
  const stack = [[0, points.length - 1]];
  while (stack.length) {
    const [a, b] = stack.pop();
    let maxD = 0;
    let idx = -1;
    for (let i = a + 1; i < b; i++) {
      const d = perpendicular(points[i], points[a], points[b]);
      if (d > maxD) {
        maxD = d;
        idx = i;
      }
    }
    if (idx !== -1 && maxD > toleranceM) {
      keep[idx] = true;
      stack.push([a, idx], [idx, b]);
    }
  }
  return points.filter((_, i) => keep[i]);
}

function perpendicular(p, a, b) {
  const ab = haversine(a, b);
  if (ab < 1) return haversine(p, a);
  const ap = haversine(a, p);
  const bp = haversine(b, p);
  const s = (ab + ap + bp) / 2;
  const area = Math.sqrt(Math.max(0, s * (s - ab) * (s - ap) * (s - bp)));
  return (2 * area) / ab;
}

function pointAlong(points, distanceM) {
  if (distanceM <= 0) return points[0];
  let left = distanceM;
  for (let i = 1; i < points.length; i++) {
    const seg = haversine(points[i - 1], points[i]);
    if (left <= seg) {
      const t = seg === 0 ? 0 : left / seg;
      return {
        lat: points[i - 1].lat + (points[i].lat - points[i - 1].lat) * t,
        lng: points[i - 1].lng + (points[i].lng - points[i - 1].lng) * t,
      };
    }
    left -= seg;
  }
  return points[points.length - 1];
}

function poisFor(courseId, line, landmarks, waterEveryKm) {
  const length = pathLength(line);
  const pois = [];
  const start = line[0];
  pois.push({
    courseId,
    name: "Start — Trg Republike",
    kind: "start",
    lat: start.lat,
    lng: start.lng,
    km: 0,
    description: "Start 39. Powerade Beogradskog maratona, Trg Republike.",
  });
  const finish = line[line.length - 1];
  pois.push({
    courseId,
    name: "Cilj — Trg Republike",
    kind: "finish",
    lat: finish.lat,
    lng: finish.lng,
    km: Math.round((length / 1000) * 10) / 10,
    description: "Cilj je opet na Trgu Republike.",
  });
  for (let km = 1; km * 1000 < length - 150; km++) {
    const p = pointAlong(line, km * 1000);
    pois.push({
      courseId,
      name: `Kilometar ${km}`,
      kind: "km",
      lat: p.lat,
      lng: p.lng,
      km,
      description: `Oznaka na ${km}. kilometru izmerene staze.`,
    });
  }
  const waterCount = Math.max(1, Math.round(length / 1000 / waterEveryKm));
  for (let i = 1; i <= waterCount; i++) {
    const km = (length / 1000) * (i / (waterCount + 1));
    const p = pointAlong(line, km * 1000);
    pois.push({
      courseId,
      name: `Okrepna stanica ${i}`,
      kind: "water",
      lat: p.lat,
      lng: p.lng,
      km: Math.round(km * 10) / 10,
      description:
        "Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.",
    });
  }
  if (courseId === "marathon") {
    const viewing = [
      ["Trg Republike", landmarks.trg, "Start, cilj i glavna gledališna zona."],
      ["Savski trg", landmarks.savski, "Prolazak pored Savskog trga, oko 5. km na zvaničnom opisu."],
      ["Beogradski sajam", landmarks.sajam, "Deonica uz sajam, pre Mostа na Adi."],
      ["Most na Adi", landmarks.ada, "Most je jedna od najotvorenijih tačaka za gledaoce."],
      ["Ušće", landmarks.usce, "Kej i park Ušće, Novi Beograd."],
      ["Slavija", landmarks.slavija, "Trg Slavija, blizu izlaska iz centra."],
      ["Palata Srbije", landmarks.palata, "Kružni tok kod opštine Novi Beograd."],
      ["Zemun, Glavna", landmarks.zemun, "Prolazak kroz Zemun."],
      ["Brankov most", landmarks.brankov, "Povratak u stari deo grada."],
      ["Kalemegdan", landmarks.kalemegdan, "Završnica uz tvrđavu."],
      ["Tašmajdan", landmarks.tasmajdan, "Park pored Takovske, rani deo staze."],
    ];
    for (const [name, coord, description] of viewing) {
      if (!coord) continue;
      let best = line[0];
      let bestD = Infinity;
      let along = 0;
      let walked = 0;
      for (let i = 1; i < line.length; i++) {
        const seg = haversine(line[i - 1], line[i]);
        const d = haversine(line[i], coord);
        walked += seg;
        if (d < bestD) {
          bestD = d;
          best = line[i];
          along = walked;
        }
      }
      const snapped = bestD < 450 ? best : coord;
      pois.push({
        courseId,
        name,
        kind: "viewing",
        lat: snapped.lat,
        lng: snapped.lng,
        km: Math.round((along / 1000) * 10) / 10,
        description: bestD < 450 ? description : `${description} Tačka je orijentir blizu staze (${Math.round(bestD)} m).`,
      });
    }
  }
  return pois;
}

function toLineString(points) {
  return {
    type: "LineString",
    coordinates: points.map((p) => [Number(p.lng.toFixed(6)), Number(p.lat.toFixed(6))]),
  };
}

async function main() {
  await mkdir(cacheDir, { recursive: true });
  const [baseElements, landmarks] = await Promise.all([loadWays(), loadLandmarks()]);
  landmarks.palata ??= { lat: 44.8196, lng: 20.4258 };
  let extra = [];
  try {
    const extraCache = path.join(cacheDir, "extra.json");
    try {
      extra = JSON.parse(await readFile(extraCache, "utf8")).elements ?? [];
    } catch {
      const query = `[out:json][timeout:80];
        way["name"~"Мост на Ади|Most na Adi|Тошин бунар|Tošin bunar|Бранков мост|Клемансо|Клеменсо"](44.72,20.28,44.90,20.62);
        out geom tags;`;
      const res = await fetch("https://overpass.openstreetmap.fr/api/interpreter", {
        method: "POST",
        headers: { "User-Agent": UA, "Content-Type": "application/x-www-form-urlencoded" },
        body: `data=${encodeURIComponent(query)}`,
        signal: AbortSignal.timeout(90000),
      });
      const text = await res.text();
      if (text.trim().startsWith("{")) {
        const json = JSON.parse(text);
        extra = json.elements ?? [];
        await writeFile(extraCache, JSON.stringify(json));
        console.log(`Extra ways: ${extra.length}`);
      }
    }
  } catch (error) {
    console.warn(String(error));
  }
  const elements = [...baseElements, ...extra];
  const anchor = landmarks.trg ?? { lat: 44.8164, lng: 20.4603 };
  const buckets = new Map(Object.keys(STREETS).map((id) => [id, []]));
  for (const el of elements) {
    if (el.type !== "way" || !el.geometry?.length || !el.tags?.name) continue;
    const name = el.tags.name;
    const mid = wayCenter(el);
    for (const [id, spec] of Object.entries(STREETS)) {
      if (!spec.re.test(name)) continue;
      if (!inBbox(mid.lat, mid.lon, spec.bbox)) continue;
      buckets.get(id).push(el);
    }
  }
  for (const [id, ways] of buckets) {
    console.log(`${id}: ${ways.length} ways`);
  }
  const graphs = new Map();
  for (const [id, ways] of buckets) graphs.set(id, buildGraph(ways));

  const courses = {};
  const allPois = [];
  const debug = {};
  for (const [id, seq, waterKm, label] of [
    ["marathon", MARATHON, 3.2, "Maraton"],
    ["half", HALF, 3.5, "Polumaraton"],
    ["10k", TEN_K, 5, "10K"],
  ]) {
    console.log(`\nTracing ${id} ...`);
    const traced = await traceCourse(seq, graphs, anchor);
    const simple = simplify(trimSpikes(traced.line), 12);
    console.log(`${id}: ${(traced.km).toFixed(2)} km, ${traced.line.length} pts -> ${simple.length}`);
    for (const note of traced.notes) console.log(" ", note);
    courses[id] = {
      id,
      name: label,
      geojson: toLineString(simple.length > 10 ? simple : traced.line),
      measuredM: pathLength(simple.length > 10 ? simple : traced.line),
    };
    const line = (simple.length > 10 ? simple : traced.line);
    allPois.push(...poisFor(id, line, landmarks, waterKm));
    debug[id] = { km: traced.km, notes: traced.notes };
  }

  const marathonLine = courses.marathon.geojson.coordinates.map(([lng, lat]) => ({ lat, lng }));
  const fiveLineRaw = [];
  {
    let left = 5000;
    fiveLineRaw.push(marathonLine[0]);
    for (let i = 1; i < marathonLine.length; i++) {
      const seg = haversine(marathonLine[i - 1], marathonLine[i]);
      if (left <= seg) {
        const t = seg === 0 ? 0 : left / seg;
        fiveLineRaw.push({
          lat: marathonLine[i - 1].lat + (marathonLine[i].lat - marathonLine[i - 1].lat) * t,
          lng: marathonLine[i - 1].lng + (marathonLine[i].lng - marathonLine[i - 1].lng) * t,
        });
        break;
      }
      fiveLineRaw.push(marathonLine[i]);
      left -= seg;
    }
  }
  courses["5k"] = {
    id: "5k",
    name: "5K",
    geojson: toLineString(fiveLineRaw),
    measuredM: pathLength(fiveLineRaw),
  };
  allPois.push(...poisFor("5k", fiveLineRaw, landmarks, 5).filter((p) => p.kind !== "water" || p.km > 2));

  const pack = {
    meta: {
      event: "39. Powerade Beogradski maraton",
      dates: "18–19. april 2026.",
      startFinish: "Trg Republike",
      source: "https://bgdmarathon.org/39-powerade-beogradski-maraton-2026/",
      approximation:
        "Zvanični GPX za 2026. nije objavljen (javni fajl na MarathonMap je trasa iz 2024, sa drugim startom). Linija prati spisak ulica sa bgdmarathon.org preko OpenStreetMap-a. Rupe kraće od nekoliko stotina metara spaja OSRM, ali samo ako taj spoj nije obilazak. Polumaraton i 10K izlaze na zvaničnu dužinu. Maraton je centarlinija ulica, oko 43,6 km umesto sertifikovanih 42,195 km, jer sertifikovana staza seče tangente a ne sredinu kolovoza. Okrepne stanice za 2026. još nisu objavljene i ravnomerno su raspoređene. Deonica od 5 km su prvih 5 km maratona — 2026. nema posebnu trku na 5 km.",
      generatedAt: new Date().toISOString(),
      measuredMeters: Object.fromEntries(Object.entries(courses).map(([id, c]) => [id, Math.round(c.measuredM)])),
      officialMeters: { marathon: 42195, half: 21097.5, "10k": 10000, "5k": 5000 },
    },
    courses: Object.values(courses).map((c) => ({
      id: c.id,
      name: c.name,
      officialDistanceM: { marathon: 42195, half: 21097.5, "10k": 10000, "5k": 5000 }[c.id],
      measuredDistanceM: Math.round(c.measuredM),
      geojson: c.geojson,
    })),
    pois: allPois,
    landmarks,
    debug,
  };
  await writeFile(outFile, JSON.stringify(pack));
  console.log("\nWrote", outFile);
  console.log(pack.meta.measuredMeters);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
