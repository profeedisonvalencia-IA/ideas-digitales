'use strict';

const stores = [
  { id: 1, brand: 'D1', name: 'D1 Calle 72', address: 'Cl. 72 #10-34, Bogotá', city: 'Bogotá', lat: 4.6532, lng: -74.0617, hours: 'Abierto hasta 21:00' },
  { id: 2, brand: 'ARA', name: 'Ara Chapinero', address: 'Cl. 53 #13-24, Bogotá', city: 'Bogotá', lat: 4.6417, lng: -74.0654, hours: 'Abierto hasta 20:30' },
  { id: 3, brand: 'D1', name: 'D1 Kennedy', address: 'Av. 68 #38 Sur-20, Bogotá', city: 'Bogotá', lat: 4.6095, lng: -74.1554, hours: 'Abierto hasta 21:00' },
  { id: 4, brand: 'ARA', name: 'Ara Marly', address: 'Cl. 50 #16-10, Bogotá', city: 'Bogotá', lat: 4.6381, lng: -74.0783, hours: 'Abierto hasta 20:30' },
  { id: 5, brand: 'D1', name: 'D1 Laureles', address: 'Cra. 76 #34-80, Medellín', city: 'Medellín', lat: 6.2450, lng: -75.5951, hours: 'Abierto hasta 21:00' },
  { id: 6, brand: 'ARA', name: 'Ara Belén', address: 'Cra. 70 #22-40, Medellín', city: 'Medellín', lat: 6.2331, lng: -75.6104, hours: 'Abierto hasta 20:30' },
  { id: 7, brand: 'D1', name: 'D1 San Diego', address: 'Cra. 43A #1-50, Medellín', city: 'Medellín', lat: 6.2318, lng: -75.5697, hours: 'Abierto hasta 21:00' },
  { id: 8, brand: 'ARA', name: 'Ara Granada', address: 'Cl. 10 #36-15, Cali', city: 'Cali', lat: 3.4521, lng: -76.5314, hours: 'Abierto hasta 21:00' },
  { id: 9, brand: 'D1', name: 'D1 Centro', address: 'Cra. 7 #12-45, Cali', city: 'Cali', lat: 3.4515, lng: -76.5320, hours: 'Abierto hasta 21:00' }
];

const state = {
  brand: 'todos',
  query: '',
  userLocation: null,
  selectedId: null
};

const map = L.map('map', { zoomControl: true }).setView([4.65, -74.08], 12);
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
  maxZoom: 19,
  attribution: '&copy; OpenStreetMap'
}).addTo(map);

const markerLayer = L.layerGroup().addTo(map);
const storeList = document.getElementById('store-list');
const resultsCount = document.getElementById('results-count');
const searchForm = document.getElementById('search-form');
const searchInput = document.getElementById('search-input');
const locateButton = document.getElementById('locate-button');
const toast = document.getElementById('message');
let toastTimer;

function haversineKm(a, b, lat, lng) {
  const earthRadius = 6371;
  const toRad = (value) => value * Math.PI / 180;
  const dLat = toRad(lat - a);
  const dLng = toRad(lng - b);
  const value = Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a)) * Math.cos(toRad(lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * earthRadius * Math.asin(Math.sqrt(value));
}

function filteredStores() {
  const query = state.query.toLowerCase().trim();
  return stores.filter((store) => {
    const matchesBrand = state.brand === 'todos' || store.brand === state.brand;
    const haystack = `${store.name} ${store.address} ${store.city} ${store.brand}`.toLowerCase();
    return matchesBrand && (!query || haystack.includes(query));
  });
}

function showToast(message) {
  toast.textContent = message;
  toast.classList.add('is-visible');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove('is-visible'), 2800);
}

function distanceLabel(store) {
  if (!state.userLocation) return '';
  const distance = haversineKm(
    state.userLocation.lat,
    state.userLocation.lng,
    store.lat,
    store.lng
  );
  return distance < 1 ? `${Math.round(distance * 1000)} m` : `${distance.toFixed(1)} km`;
}

function renderMarkers(items) {
  markerLayer.clearLayers();
  for (const store of items) {
    const icon = L.divIcon({
      className: '',
      html: `<div class="custom-marker ${store.brand.toLowerCase()}"><span>${store.brand}</span></div>`,
      iconSize: [38, 38],
      iconAnchor: [19, 38],
      popupAnchor: [0, -34]
    });

    const marker = L.marker([store.lat, store.lng], { icon })
      .bindPopup(`
        <div class="store-popup">
          <strong class="popup-title">${store.name}</strong>
          <span class="popup-address">${store.address}</span><br>
          <a class="popup-link" href="https://www.google.com/maps/dir/?api=1&destination=${store.lat},${store.lng}" target="_blank" rel="noopener">Cómo llegar →</a>
        </div>
      `, { className: 'store-popup' })
      .on('click', () => selectStore(store.id, false));

    marker.addTo(markerLayer);
  }
}

function renderList(items) {
  resultsCount.textContent = `${items.length} ${items.length === 1 ? 'tienda' : 'tiendas'}`;

  if (!items.length) {
    storeList.innerHTML = '<p class="empty-state">No encontramos tiendas con estos filtros.</p>';
    return;
  }

  storeList.innerHTML = '';
  items.forEach((store) => {
    const card = document.createElement('button');
    card.type = 'button';
    card.className = `store-card${state.selectedId === store.id ? ' is-selected' : ''}`;
    card.dataset.storeId = store.id;
    card.innerHTML = `
      <span class="store-icon ${store.brand.toLowerCase()}">${store.brand}</span>
      <span class="store-info">
        <strong>${store.name}</strong>
        <span>${store.address}</span>
      </span>
      <span class="distance">${distanceLabel(store)}</span>
    `;
    card.addEventListener('click', () => selectStore(store.id, true));
    storeList.appendChild(card);
  });
}

function selectStore(id, openPopup) {
  const store = stores.find((item) => item.id === id);
  if (!store) return;
  state.selectedId = id;
  map.flyTo([store.lat, store.lng], 15, { duration: 0.7 });
  renderList(filteredStores());

  if (openPopup) {
    markerLayer.eachLayer((marker) => {
      const position = marker.getLatLng();
      if (position.lat === store.lat && position.lng === store.lng) marker.openPopup();
    });
  }
}

function render() {
  const items = filteredStores();
  renderMarkers(items);
  renderList(items);
  if (items.length) {
    const bounds = L.latLngBounds(items.map((store) => [store.lat, store.lng]));
    map.fitBounds(bounds, { padding: [45, 45], maxZoom: 14 });
  }
}

document.querySelectorAll('.filter').forEach((button) => {
  button.addEventListener('click', () => {
    document.querySelectorAll('.filter').forEach((item) => {
      item.classList.remove('is-active');
      item.setAttribute('aria-pressed', 'false');
    });
    button.classList.add('is-active');
    button.setAttribute('aria-pressed', 'true');
    state.brand = button.dataset.brand;
    render();
  });
});

searchForm.addEventListener('submit', (event) => event.preventDefault());

searchInput.addEventListener('input', () => {
  state.query = searchInput.value;
  render();
});

locateButton.addEventListener('click', () => {
  if (!navigator.geolocation) {
    showToast('Tu navegador no permite acceder a la ubicación.');
    return;
  }
  locateButton.disabled = true;
  navigator.geolocation.getCurrentPosition(
    ({ coords }) => {
      state.userLocation = { lat: coords.latitude, lng: coords.longitude };
      locateButton.disabled = false;
      L.circle([coords.latitude, coords.longitude], {
        radius: 180,
        color: '#3478f6',
        fillColor: '#3478f6',
        fillOpacity: 0.25
      }).addTo(map);
      map.flyTo([coords.latitude, coords.longitude], 14);
      renderList(filteredStores());
      showToast('Ubicación encontrada');
    },
    () => {
      locateButton.disabled = false;
      showToast('No pudimos acceder a tu ubicación');
    },
    { enableHighAccuracy: true, timeout: 10000 }
  );
});

render();
