/* Vayu interactive preview — mirrors the Flutter screens in mobile_app/lib */

const AQI_BANDS = [
  { max: 12,       label: 'Good',            color: '#027e06',
    tip: 'Enjoy your outdoor activities!' },
  { max: 35.4,     label: 'Moderate',        color: '#87814a',
    tip: 'Sensitive individuals should reduce prolonged outdoor exertion.' },
  { max: 55.4,     label: 'Sensitive',       color: '#ff9800',
    tip: 'People with respiratory issues should limit outdoor activities.' },
  { max: 150.4,    label: 'Unhealthy',       color: '#e53935',
    tip: 'Everyone should reduce prolonged outdoor exertion.' },
  { max: 250.4,    label: 'Very unhealthy',  color: '#8e24aa',
    tip: 'Wear a mask and avoid outdoor activities.' },
  { max: Infinity, label: 'Hazardous',       color: '#800000',
    tip: 'Avoid outdoor activities and stay indoors.' },
];

function band(value) {
  return AQI_BANDS.find((b) => value <= b.max) || AQI_BANDS[AQI_BANDS.length - 1];
}

const PLACES = [
  { name: 'Thamel, Kathmandu',   lat: 27.7154, lng: 85.3123, value: 28,  temp: 24, hum: 61, sensor: 'ESP32' },
  { name: 'Patan Durbar Square', lat: 27.6727, lng: 85.3255, value: 41,  temp: 26, hum: 55, sensor: 'ESP32' },
  { name: 'Boudhanath Stupa',    lat: 27.7215, lng: 85.3620, value: 9,   temp: 22, hum: 66, sensor: 'ESP32-S3' },
  { name: 'Swayambhunath',       lat: 27.7149, lng: 85.2904, value: 63,  temp: 25, hum: 58, sensor: 'ESP32' },
  { name: 'Bhaktapur Durbar',    lat: 27.6722, lng: 85.4278, value: 118, temp: 27, hum: 49, sensor: 'ESP32' },
  { name: 'Pashupatinath',       lat: 27.7104, lng: 85.3487, value: 14,  temp: 23, hum: 63, sensor: 'ESP32' },
  { name: 'Kirtipur',            lat: 27.6797, lng: 85.2793, value: 6,   temp: 21, hum: 70, sensor: 'ESP32' },
  { name: 'Baneshwor',           lat: 27.6893, lng: 85.3395, value: 172, temp: 28, hum: 44, sensor: 'ESP32' },
  { name: 'Lalitpur Ring Road',  lat: 27.6644, lng: 85.3098, value: 33,  temp: 25, hum: 57, sensor: 'ESP32' },
  { name: 'Balaju',              lat: 27.7356, lng: 85.3020, value: 22,  temp: 23, hum: 60, sensor: 'ESP32' },
];

const state = {
  screen: 'map',
  history: [],
  place: PLACES[0],
  connected: true,
  favourites: [PLACES[0].name, PLACES[2].name, PLACES[6].name],
  series: [],
};

const $  = (sel, root = document) => root.querySelector(sel);
const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];

/* ─────────────────────────── navigation ─────────────────────────── */

const TITLES = { map: 'Map', quality: 'Air Quality', device: 'Device', profile: 'Profile' };

function showScreen(name, remember = true) {
  if (remember && name !== state.screen) state.history.push(state.screen);
  state.screen = name;
  $$('.screen').forEach((s) => s.classList.toggle('active', s.dataset.screen === name));
  $$('.nav-item').forEach((n) => n.classList.toggle('active', n.dataset.tab === name));
  $('#screen-title').textContent = TITLES[name] || 'Vayu';
}

function toast(message) {
  const el = $('#toast');
  el.textContent = message;
  el.classList.add('show');
  clearTimeout(toast._t);
  toast._t = setTimeout(() => el.classList.remove('show'), 2100);
}

$$('.nav-item').forEach((btn) =>
  btn.addEventListener('click', () => showScreen(btn.dataset.tab, false))
);
$('#back-btn').addEventListener('click', () => {
  if (state.history.length) showScreen(state.history.pop(), false);
  else toast('Already at the start of the app');
});
$('#bell-btn').addEventListener('click', () =>
  toast(`Air quality alert: AQI ${state.place.value} in ${state.place.name}`)
);

/* ─────────────────────────── map screen ─────────────────────────── */

const layer = $('#aqi-layer');

function renderDots() {
  layer.innerHTML = '';
  PLACES.forEach((place, i) => {
    const b = band(place.value);
    const dot = document.createElement('button');
    dot.className = 'aqi-dot';
    dot.type = 'button';
    // deterministic pseudo-position inside the map frame
    const x = 12 + ((i * 83 + 41) % 76);
    const y = 20 + ((i * 57 + 23) % 42);
    dot.style.left = `${x}%`;
    dot.style.top = `${y}%`;
    dot.style.background = b.color;
    dot.textContent = Math.round(place.value);
    dot.title = `${place.name} · ${b.label}`;
    if (place === state.place) dot.classList.add('selected');
    dot.addEventListener('click', () => selectPlace(place));
    layer.appendChild(dot);
  });
}

function selectPlace(place) {
  state.place = place;
  const b = band(place.value);
  $('#place-name').textContent = place.name;
  $('#place-updated').textContent = 'updated just now';
  $('#place-pill').textContent = b.label;
  $('#place-pill').style.background = b.color;
  $('#place-aqi').textContent = Math.round(place.value);
  $('#place-aqi').style.color = b.color;
  $('#place-tip').textContent = b.tip;
  $('#place-temp').textContent = `${place.temp}°`;
  $('#place-hum').textContent = `${place.hum}%`;
  $('#place-sensor').textContent = place.sensor;
  $('#stat-aqi').textContent = Math.round(place.value);
  const favBtn = $('#fav-btn');
  const saved = state.favourites.includes(place.name);
  favBtn.classList.toggle('saved', saved);
  favBtn.textContent = saved ? '★ Saved' : '☆ Save to favourites';
  renderDots();
}

$('#fav-btn').addEventListener('click', () => {
  const name = state.place.name;
  if (state.favourites.includes(name)) {
    state.favourites = state.favourites.filter((n) => n !== name);
    toast(`Removed ${name} from favourites`);
  } else {
    state.favourites = [...state.favourites, name];
    toast(`Added ${name} to favourites`);
  }
  $('#fav-count').textContent = state.favourites.length;
  renderFavourites();
  selectPlace(state.place);
});

$('#route-btn').addEventListener('click', () => {
  toast('Route mode: measuring along your path…');
  setTimeout(() => showScreen('quality'), 650);
});

/* search */
const results = $('#search-results');
$('#search-input').addEventListener('input', (e) => {
  const q = e.target.value.trim().toLowerCase();
  results.innerHTML = '';
  if (!q) { results.classList.remove('open'); return; }
  const hits = PLACES.filter((p) => p.name.toLowerCase().includes(q));
  if (!hits.length) {
    results.innerHTML = '<button type="button">No place found in the demo map</button>';
  } else {
    hits.forEach((p) => {
      const b = band(p.value);
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.innerHTML = `${p.name}<small>AQI ${Math.round(p.value)} · ${b.label}</small>`;
      btn.addEventListener('click', () => {
        selectPlace(p);
        $('#search-input').value = '';
        results.classList.remove('open');
        toast(`Showing ${p.name}`);
      });
      results.appendChild(btn);
    });
  }
  results.classList.add('open');
});
$('#locate-btn').addEventListener('click', () => {
  selectPlace(PLACES[0]);
  toast('Centred on your location (Kathmandu)');
});
document.addEventListener('click', (e) => {
  if (!e.target.closest('.searchbar') && !e.target.closest('.search-results')) {
    results.classList.remove('open');
  }
});

/* ─────────────────────────── air quality ─────────────────────────── */

function renderQuality() {
  const p = state.place;
  const b = band(p.value);
  $('#gauge-value').textContent = Math.round(p.value);
  $('#gauge-label').textContent = b.label;
  $('#gauge-label').style.color = b.color;
  $('#gauge-tip').textContent = b.tip;
  const fill = $('#gauge-fill');
  fill.style.stroke = b.color;
  const pct = Math.min(p.value, 300) / 300;
  fill.style.strokeDashoffset = String(314 * (1 - pct));
  $('#q-pm').textContent = p.value.toFixed(1);
  $('#q-temp').textContent = `${p.temp}°`;
  $('#q-hum').textContent = `${p.hum}%`;
  $('#q-batt').textContent = '86%';
  drawSpark();
}

function drawSpark() {
  const svg = $('#spark');
  const base = state.place.value;
  const pts = state.series.map((v, i) => {
    const x = (i / (state.series.length - 1)) * 300;
    const y = 80 - Math.min(v, 200) / 200 * 70;
    return [x, y];
  });
  const line = pts.map(([x, y], i) => `${i ? 'L' : 'M'}${x.toFixed(1)} ${y.toFixed(1)}`).join(' ');
  const area = `${line} L300 90 L0 90 Z`;
  const c = band(base).color;
  svg.innerHTML = `
    <defs>
      <linearGradient id="sparkFill" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${c}" stop-opacity="0.28"/>
        <stop offset="100%" stop-color="${c}" stop-opacity="0"/>
      </linearGradient>
    </defs>
    <path d="${area}" fill="url(#sparkFill)"/>
    <path d="${line}" fill="none" stroke="${c}" stroke-width="2.4" stroke-linecap="round"/>
    <circle cx="${pts[pts.length - 1][0]}" cy="${pts[pts.length - 1][1]}" r="3.4" fill="${c}"/>`;
}

function renderFavourites() {
  const list = $('#fav-list');
  list.innerHTML = '';
  state.favourites.forEach((name) => {
    const p = PLACES.find((x) => x.name === name);
    if (!p) return;
    const b = band(p.value);
    const row = document.createElement('button');
    row.type = 'button';
    row.className = 'fav-row';
    row.style.width = '100%';
    row.style.font = 'inherit';
    row.style.textAlign = 'left';
    row.innerHTML = `
      <span class="fav-dot" style="background:${b.color}">${Math.round(p.value)}</span>
      <div><b>${p.name}</b><small>${b.label}</small></div>
      <span style="color:#7d8996">›</span>`;
    row.addEventListener('click', () => { selectPlace(p); showScreen('map'); });
    list.appendChild(row);
  });
  $('#fav-count').textContent = state.favourites.length;
}

/* ─────────────────────────── device ─────────────────────────── */

const DEVICES = [
  { name: 'Vayu · ESP32', id: 'A4:CF:12:8E:31:0B', rssi: -46, bars: 3 },
  { name: 'Vayu · ESP32-S3', id: 'A4:CF:12:8E:44:7F', rssi: -71, bars: 2 },
  { name: 'Vayu · Node', id: 'D8:3A:DD:0C:19:52', rssi: -88, bars: 1 },
];

function renderDevices() {
  const list = $('#device-list');
  list.innerHTML = '';
  DEVICES.forEach((d, i) => {
    const btn = document.createElement('button');
    const connected = state.connected && i === 0;
    btn.type = 'button';
    btn.className = `device-row${connected ? ' connected' : ''}`;
    btn.innerHTML = `
      <span class="signal">${[1, 2, 3].map((n) => `<i class="${n <= d.bars ? 'on' : ''}" style="height:${n * 4 + 2}px"></i>`).join('')}</span>
      <div><b>${d.name}</b><small>${d.id} · ${d.rssi} dBm</small></div>
      <span style="font-size:10.5px;font-weight:700;color:${connected ? '#6F35A5' : '#7d8996'}">${connected ? 'connected' : 'tap'}</span>`;
    btn.addEventListener('click', () => {
      state.connected = true;
      renderDevices();
      toast(`Connected to ${d.name}`);
    });
    list.appendChild(btn);
  });
  $('#live-tag').textContent = state.connected ? 'connected' : 'disconnected';
  $('#live-tag').style.color = state.connected ? '#2EA46A' : '#e53935';
}

$('#scan-btn').addEventListener('click', () => {
  $('#ble-sub').textContent = 'Scanning…';
  toast('Scanning for BLE services');
  setTimeout(() => {
    $('#ble-sub').textContent = `${DEVICES.length} sensors found`;
    renderDevices();
  }, 900);
});

/* live canvas stream */
const canvas = $('#live-canvas');
const ctx = canvas.getContext('2d');
const streams = { pm: [], hum: [], tmp: [] };

function pushStream() {
  const base = state.place.value;
  streams.pm.push(Math.max(2, base + (Math.random() - 0.5) * 10));
  streams.hum.push(45 + Math.random() * 30);
  streams.tmp.push(18 + Math.random() * 12);
  Object.values(streams).forEach((s) => { if (s.length > 120) s.shift(); });
}

function drawStream() {
  const w = canvas.width, h = canvas.height;
  ctx.clearRect(0, 0, w, h);
  ctx.strokeStyle = '#eef0f5';
  ctx.lineWidth = 1;
  for (let i = 1; i < 4; i++) {
    ctx.beginPath();
    ctx.moveTo(0, (h / 4) * i);
    ctx.lineTo(w, (h / 4) * i);
    ctx.stroke();
  }
  const draw = (data, color, scale, offset) => {
    ctx.beginPath();
    data.forEach((v, i) => {
      const x = (i / 119) * w;
      const y = h - Math.min(v / scale, 1) * (h - 14) - offset;
      i ? ctx.lineTo(x, y) : ctx.moveTo(x, y);
    });
    ctx.strokeStyle = color;
    ctx.lineWidth = 2;
    ctx.lineJoin = 'round';
    ctx.stroke();
  };
  draw(streams.pm, '#6F35A5', 200, 0);
  draw(streams.hum, '#2EA46A', 100, 0);
  draw(streams.tmp, '#f2a038', 50, 0);
}

/* ─────────────────────────── profile ─────────────────────────── */

$$('.menu-row').forEach((row) => {
  row.addEventListener('click', () => {
    const kind = row.dataset.menu;
    if (kind === 'favorites') {
      showScreen('quality');
      toast('Your saved locations');
    } else if (kind === 'colors') {
      const guide = $('#color-guide');
      guide.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
      toast('AQI colour guide');
    } else if (kind === 'password') {
      toast('Change password screen (PIN verified)');
    } else {
      toast('Logged out — see you soon');
    }
  });
});

$('#edit-btn').addEventListener('click', () => toast('Edit profile opened'));

/* ─────────────────────────── boot ─────────────────────────── */

function seedSeries() {
  const base = state.place.value;
  state.series = Array.from({ length: 12 }, (_, i) =>
    Math.max(3, base + Math.sin(i / 1.7) * base * 0.35 + (Math.random() - 0.5) * 6)
  );
}

function tick() {
  const now = new Date();
  $('#clock').textContent = `${now.getHours()}:${String(now.getMinutes()).padStart(2, '0')}`;
}

function boot() {
  seedSeries();
  for (let i = 0; i < 90; i++) pushStream();
  selectPlace(state.place);
  renderQuality();
  renderFavourites();
  renderDevices();
  drawStream();
  tick();
  setInterval(tick, 20000);

  // gentle live drift, like the real notification stream
  setInterval(() => {
    pushStream();
    drawStream();
    const p = state.place;
    const drift = (Math.random() - 0.5) * 1.6;
    p.value = Math.max(3, Math.min(260, p.value + drift));
    state.series = [...state.series.slice(1), p.value];
    selectPlace(p);
    renderQuality();
  }, 1800);

  // respect ?screen= deep links
  const wanted = new URLSearchParams(location.search).get('screen');
  if (wanted && TITLES[wanted]) showScreen(wanted, false);
}

boot();
