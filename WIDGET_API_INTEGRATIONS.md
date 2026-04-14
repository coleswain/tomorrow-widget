# Widget API Integrations Guide

This guide covers integrating with Tomorrow.io APIs and services for widget functionality: service patterns, API examples, and integration code.

**When to use**: Reference during Phase 2 (Data & Functionality) of the development workflow.

Use Builders MCP tool for api discovery, below are MDS and user settings related endpoints.

## MDS Integration

### Quick Start
```jsx
// src/services/parameter-metadata.js
import { init, getMDTypeEntries } from '@climacell/mds-client-sdk';
import { mapMetadata, mapColorMapPresets } from '@climacell/mds-saas-ui-sdk';
import { fetcher } from '@climacell/client-modules/src/fetcher';

// Initialize and fetch
await init({ fetcher, baseUrl: 'https://storage.googleapis.com', bucket: 'tomorrow-mds-public' });

const [rawMetadata, rawColorMaps] = await Promise.all([
  getMDTypeEntries({ typeName: 'saas-ui' }),
  getMDTypeEntries({ typeName: 'color-map-presets' }),
]);

// Transform with SDK mappers
const colorMaps = mapColorMapPresets({ colorMapPresets: rawColorMaps, isRc: false });
const metadata = mapMetadata({ metadata: rawMetadata, colorMaps, isRc: false });

// Access transformed metadata
console.log(metadata.temperature.shortName);   // "Temperature"
console.log(metadata.temperature.defaultUnit); // "C"
```

**For comprehensive MDS implementation**: See [`docs/MDS_PARAMETER_METADATA_GUIDE.md`](docs/MDS_PARAMETER_METADATA_GUIDE.md) for:
- Full `mapMetadata` and `mapColorMapPresets` API reference
- Complete transformed metadata output structure
- Caching and service patterns
- Unit conversion integration

## User Settings & Preferences

### Quick Start
```jsx
// src/services/user-settings.js
import sdk from '@climacell/widgets-sdk';

export const getUserSettings = async () => {
  const accessToken = sdk.host.getAccessToken();
  
  const url = new URL('https://api.tomorrow.io/v4/users/me');
  url.searchParams.append('jwt', accessToken);
  
  const response = await fetch(url, {
    method: 'GET',
    headers: { 'Accept': 'application/json' }
  });
  
  if (!response.ok) {
    throw new Error(`User settings API error: ${response.status}`);
  }
  
  const userData = await response.json();
  
  return {
    units: userData.data.user.settings?.units || {},
    timezone: userData.data.user.settings?.timezone || 'UTC',
    theme: userData.data.user.appState?.colorTheme || 'classic',
    timeFormat: userData.data.user.settings?.timeFormat || '24h',
  };
};
```

**📖 For comprehensive user settings integration**: See [`docs/USER_SETTINGS_INTEGRATION_GUIDE.md`](docs/USER_SETTINGS_INTEGRATION_GUIDE.md) for:
- Complete user settings schema and API patterns
- Unit conversion with user preferences
- Theme and display preference handling
- Caching strategies and performance optimization

**📖 For shared service patterns**: See [`docs/SHARED_API_SERVICES_GUIDE.md`](docs/SHARED_API_SERVICES_GUIDE.md) for:
- Standardized authentication patterns
- Reusable API request utilities
- Common caching implementations

## Timezone Integration

### Quick Start
```jsx
// src/services/timezone-api.js
import { getUserSettings } from './user-settings';

export const formatTimeInUserTimezone = async (utcDate, formatString = 'yyyy-MM-dd HH:mm') => {
  try {
    const { timezone } = await getUserSettings();
    
    return new Intl.DateTimeFormat('en-US', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: 'numeric',
      minute: '2-digit',
      timeZone: timezone,
      hour12: false
    }).format(new Date(utcDate));
  } catch (error) {
    console.warn('Timezone formatting failed, using UTC:', error);
    return new Date(utcDate).toISOString().slice(0, 16).replace('T', ' ');
  }
};
```

**📖 For comprehensive timezone handling**: See [`docs/USER_TIMEZONE_INTEGRATION_GUIDE.md`](docs/USER_TIMEZONE_INTEGRATION_GUIDE.md) for:
- Complete timezone utility functions
- React hooks for timezone management  
- Chart integration with timezone-aware labels
- Performance optimization and caching strategies

## Google Maps API
### Location Search - for locations unrelated to Tomorrow.io
```jsx
// src/services/location-api.js
import sdk from '@climacell/widgets-sdk';

export const searchLocations = async (query) => {
  const apiKey = sdk.host.getGoogleMapsApiKey();

  const response = await fetch(
    `https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${encodeURIComponent(query)}&key=${apiKey}`,
    {
      method: 'GET',
    }
  );

  if (!response.ok) {
    throw new Error(`Google Maps API error: ${response.status}`);
  }

  const data = await response.json();

  return data.predictions.map(prediction => ({
    id: prediction.place_id,
    name: prediction.description,
    types: prediction.types,
  }));
};

export const getLocationDetails = async (placeId) => {
  const apiKey = sdk.host.getGoogleMapsApiKey();

  const response = await fetch(
    `https://maps.googleapis.com/maps/api/place/details/json?place_id=${placeId}&fields=geometry,name,formatted_address&key=${apiKey}`,
    {
      method: 'GET',
    }
  );

  if (!response.ok) {
    throw new Error(`Google Maps API error: ${response.status}`);
  }

  const data = await response.json();
  const { result } = data;

  return {
    name: result.name,
    address: result.formatted_address,
    lat: result.geometry.location.lat,
    lng: result.geometry.location.lng,
  };
};
```

## Mapbox GL JS

### Basic Map Setup
```jsx
// src/components/map/map.jsx
import { useEffect, useRef } from 'react';
import mapboxgl from 'mapbox-gl';
import sdk from '@climacell/widgets-sdk';

export const MapComponent = ({ lat, lng, onLocationChange }) => {
  const mapContainer = useRef(null);
  const map = useRef(null);
  
  useEffect(() => {
    if (map.current) return;
    
    // Get Mapbox access token from SDK
    mapboxgl.accessToken = sdk.host.getMapboxAccessToken();
    
    map.current = new mapboxgl.Map({
      container: mapContainer.current,
      style: 'mapbox://styles/climacell/ckzb63jqc000714olm0nd0lts', // Light map
      center: [lng, lat],
      zoom: 10
    });
    
    // Add click handler
    map.current.on('click', (e) => {
      const { lng, lat } = e.lngLat;
      onLocationChange({ lat, lng });
    });
    
    return () => map.current?.remove();
  }, []);
  
  // Update map center when props change
  useEffect(() => {
    if (map.current) {
      map.current.setCenter([lng, lat]);
    }
  }, [lat, lng]);
  
  return <div ref={mapContainer} style={{ width: '100%', height: '400px' }} />;
};
```

### Weather Data Visualization
```jsx
export const addWeatherLayer = (map, weatherData) => {
  map.addSource('weather-data', {
    type: 'geojson',
    data: {
      type: 'FeatureCollection',
      features: weatherData.map(point => ({
        type: 'Feature',
        geometry: {
          type: 'Point',
          coordinates: [point.lng, point.lat]
        },
        properties: {
          temperature: point.temperature,
          severity: point.severity || 0
        }
      }))
    }
  });
  
  map.addLayer({
    id: 'weather-points',
    type: 'symbol',
    source: 'weather-data',
    layout: {
      'icon-image': 'pin-selected', // Use Mapbox Studio asset
      'icon-size': 0.8,
    }
  });
};
```

## Custom Hooks for API Integration

### Weather Data Hook
```jsx
// src/hooks/use-weather-data.js
import { useState, useEffect, useCallback } from 'react';
import { fetchWeatherData } from '../services/weather-api';

export const useWeatherData = (lat, lng, parameters) => {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  
  const fetchData = useCallback(async () => {
    if (!lat || !lng) return;
    
    setLoading(true);
    try {
      const weatherData = await fetchWeatherData(lat, lng, parameters);
      setData(weatherData);
    } finally {
      setLoading(false);
    }
  }, [lat, lng, parameters]);
  
  useEffect(() => {
    fetchData();
  }, [fetchData]);
  
  return { data, loading, refetch: fetchData };
};
```

### User Settings Hook
```jsx
// src/hooks/use-user-settings.js
import { useState, useEffect } from 'react';
import { getUserSettings } from '../services/accounts-api';

export const useUserSettings = () => {
  const [settings, setSettings] = useState(null);
  const [loading, setLoading] = useState(true);
  
  useEffect(() => {
    const loadSettings = async () => {
      try {
        const userSettings = await getUserSettings();
        setSettings(userSettings);
      } catch (error) {
        console.warn('Failed to load user settings:', error);
        // Provide sensible defaults
        setSettings({
          units: 'metric',
          timezone: 'UTC',
          theme: 'classic',
          temperatureUnit: 'celsius',
        });
      } finally {
        setLoading(false);
      }
    };
    
    loadSettings();
  }, []);
  
  return { settings, loading };
};
```

## Error Handling Strategy

### API Error Boundaries
Since widgets should let errors bubble up to the container, focus on providing meaningful error messages:

```jsx
// Good: Descriptive errors that help debugging
export const fetchData = async (params) => {
  try {
    const response = await fetch(apiUrl);
    if (!response.ok) {
      throw new Error(`API request failed: ${response.status} ${response.statusText} - ${apiUrl}`);
    }
    return await response.json();
  } catch (error) {
    // Add context to the error
    throw new Error(`Weather data fetch failed: ${error.message}`);
  }
};
```

### Graceful Degradation
```jsx
// Provide fallbacks when possible
export const getParameterMetadataWithFallback = async (parameterName) => {
  try {
    return await getParameterMetadata(parameterName);
  } catch (error) {
    console.warn(`Metadata unavailable for ${parameterName}, using defaults`);
    return {
      shortName: parameterName,
      defaultUnit: 'unknown',
      chart: null,
    };
  }
};
```

## Related Documentation

- **[MDS Parameter Metadata Guide](docs/MDS_PARAMETER_METADATA_GUIDE.md)** - Complete MDS integration patterns
- 📖 **[User Settings Integration Guide](docs/USER_SETTINGS_INTEGRATION_GUIDE.md)** - Comprehensive user preferences handling  
- 📖 **[User Timezone Integration Guide](docs/USER_TIMEZONE_INTEGRATION_GUIDE.md)** - Timezone utilities and formatting
- 📖 **[Shared API Services Guide](docs/SHARED_API_SERVICES_GUIDE.md)** - Common service patterns and utilities
- **[Unit Conversion Guide](docs/MDS_UNIT_CONVERSION_GUIDE.md)** - Dynamic unit conversion with MDS metadata
