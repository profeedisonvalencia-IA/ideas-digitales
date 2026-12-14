'use strict';

const cityCatalog = [
  {
    city: 'Bogotá',
    lat: 4.648,
    lng: -74.086,
    zones: ['Chapinero', 'Kennedy', 'Suba', 'Cedritos', 'Fontibón', 'Usaquén', 'Engativá', 'Bosa', 'La Soledad', 'Marly', 'Teusaquillo', 'Centro']
  },
  {
    city: 'Medellín',
    lat: 6.247,
    lng: -75.563,
    zones: ['Laureles', 'Belén', 'San Diego', 'El Poblado', 'Envigado', 'Manrique', 'Aranjuez', 'Robledo', 'Itagüí', 'Estadio', 'Buenos Aires', 'Castilla']
  },
  {
    city: 'Cali',
    lat: 3.437,
    lng: -76.522,
    zones: ['Centro', 'Granada', 'San Fernando', 'Ciudad Jardín', 'Pance', 'Chipichape', 'Norte', 'Sur', 'Chiminangos', 'Pasoancho', 'Siloé', 'Aguablanca']
  },
  {
    city: 'Barranquilla',
    lat: 10.968,
    lng: -74.781,
    zones: ['Norte', 'Sur', 'Centro', 'Prado', 'Alfonso López', 'Riomar', 'Soledad', 'Las Torres', 'Ciudad Jardín', 'El Bosque', 'Simón Bolívar', 'Villa Carolina']
  },
  {
    city: 'Cartagena',
    lat: 10.391,
    lng: -75.479,
    zones: ['Centro', 'Bocagrande', 'El Laguito', 'Getsemaní', 'Crespo', 'Bosque', 'Olaya', 'Pie del Cerro', 'Armenia', 'Cañaveral', 'Manga', 'Castillogrande']
  },
  {
    city: 'Bucaramanga',
    lat: 7.119,
    lng: -73.122,
    zones: ['Cabecera', 'Centro', 'San Francisco', 'Provenza', 'Floridablanca', 'Girón', 'El Prado', 'Alarcón', 'Piedecuesta', 'Niza', 'Lagos', 'La Feria']
  },
  {
    city: 'Pereira',
    lat: 4.813,
    lng: -75.696,
    zones: ['Centro', 'Circunvalar', 'Dosquebradas', 'Boston', 'Álamos', 'Batán', 'Japón', 'Poblado', 'Villavicencio', 'Versalles', 'La Rebeca', 'Cuba']
  },
  {
    city: 'Manizales',
    lat: 5.068,
    lng: -75.517,
    zones: ['Centro', 'Palogrande', 'La Francia', 'Chipre', 'Alto Prado', 'La Enea', 'Cable Plaza', 'Milán', 'Estambul', 'San Marcel', 'Mango', 'Fatima']
  }
];

const stores = cityCatalog.flatMap((city, cityIndex) =>
  city.zones.map((zone, zoneIndex) => {
    const brand = (cityIndex + zoneIndex) % 2 === 0 ? 'D1' : 'ARA';
    const latOffset = ((zoneIndex % 4) - 1.5) * 0.012;
    const lngOffset = (((zoneIndex + cityIndex) % 5) - 2) * 0.013;
    return {
      id: cityIndex * city.zones.length + zoneIndex + 1,
      brand,
      name: `${brand === 'D1' ? 'D1' : 'Ara'} ${zone}`,
      address: `${zoneIndex % 2 === 0 ? 'Cl.' : 'Cra.'} ${20 + zoneIndex * 3} #${10 + cityIndex}-${20 + zoneIndex * 4}, ${city.city}`,
      city: city.city,
      lat: city.lat + latOffset,
      lng: city.lng + lngOffset,
      hours: brand === 'D1' ? 'Abierto hasta 21:00' : 'Abierto hasta 20:30'
    };
  })
);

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
