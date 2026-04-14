# Shared API Services Guide

Common service patterns and utilities used across multiple Tomorrow.io widget features. This guide provides reusable code patterns to avoid duplication across feature-specific guides.

## Table of Contents

1. [Authentication Service](#authentication-service)
2. [User Settings Service](#user-settings-service)
3. [MDS Client Setup](#mds-client-setup)
4. [Common Error Handling](#common-error-handling)

## Authentication Service

### SDK Token Access Pattern

All Tomorrow.io API calls require JWT authentication. Use this consistent pattern:

```javascript
// src/services/auth.js
import sdk from '@climacell/widgets-sdk';

/**
 * Get authentication token from SDK
 * @returns {Promise<string>} JWT token
 */
export const getAccessToken = async () => {
  return await sdk.host.getAccessToken();
};

/**
 * Build authenticated URL with JWT query parameter
 * @param {string} baseUrl - Base API URL (e.g 'https://api.tomorrow.io/v4/timelines',)
 * @param {string} token - JWT token
 * @returns {URL} URL object with jwt parameter
 */
export const buildAuthenticatedUrl = (baseUrl, token) => {
  const url = new URL(baseUrl);
  url.searchParams.append('jwt', token);
  return url;
};
```

### Standard API Request Pattern

```javascript
/**
 * Make authenticated API request
 * @param {string} endpoint - API endpoint URL
 * @param {Object} options - Fetch options (method, headers, body, etc.)
 * @returns {Promise<Object>} API response data
 */
export const makeAuthenticatedRequest = async (endpoint, options = {}) => {
  const token = await getAccessToken();
  const url = buildAuthenticatedUrl(endpoint, token);
  
  const response = await fetch(url, {
    method: 'GET',
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      ...options.headers
    },
    ...options
  });
  
  return await response.json();
};
```

## User Settings Service

### Standard User Settings Fetch

```javascript
// src/services/user-settings.js
import { makeAuthenticatedRequest } from './auth';

const ACCOUNTS_API = {
  BASE_URL: 'https://api.tomorrow.io/v4',
  ENDPOINTS: {
    USERS_ME: '/users/me'
  }
};

// Cache for user settings
let cachedUserSettings = null;
let cacheTimestamp = null;
let settingsPromise = null;

const CACHE_DURATION = 5 * 60 * 1000; // 5 minutes

/**
 * Fetch user settings with caching
 * @param {Object} options - Options for fetch behavior
 * @param {boolean} options.forceRefresh - Force refresh cache
 * @returns {Promise<Object>} User settings object
 */
export const getUserSettings = async (options = {}) => {
  // Return cached data if valid and not forcing refresh
  if (!options.forceRefresh && cachedUserSettings && cacheTimestamp) {
    const age = Date.now() - cacheTimestamp;
    if (age < CACHE_DURATION) {
      return cachedUserSettings;
    }
  }

  // If there's already a fetch in progress, return that promise
  if (!options.forceRefresh && settingsPromise) {
    return settingsPromise;
  }

  // Create and cache the fetch promise
  settingsPromise = (async () => {
    const endpoint = `${ACCOUNTS_API.BASE_URL}${ACCOUNTS_API.ENDPOINTS.USERS_ME}`;
    const apiResponse = await makeAuthenticatedRequest(endpoint);
    
    const userSettings = apiResponse.data.user.settings || {};
    
    // Extract common settings
    const result = {
      units: userSettings.units || {},
      timezone: userSettings.timezone || 'UTC',
      timeFormat: userSettings.timeFormat || '24h',
      windDirectionFormat: userSettings.windDirectionFormat || 'degrees',
      locationDisplayFormat: userSettings.locationDisplayFormat || 'ADDRESS',
      theme: userSettings.theme || 'classic',
      _raw: userSettings
    };
    
    // Cache the result
    cachedUserSettings = result;
    cacheTimestamp = Date.now();
    
    // Clear the promise cache when done
    settingsPromise = null;
    
    return result;
  })();

  return settingsPromise;
};

/**
 * Get specific unit preference
 * @param {string} unitType - Type of unit (temperature, speed, etc.)
 * @param {Object} userSettings - Optional cached user settings
 * @returns {Promise<string|null>} Unit preference or null
 */
export const getUnitPreference = async (unitType, userSettings = null) => {
  const settings = userSettings || await getUserSettings();
  return settings.units[unitType] || null;
};

/**
 * Clear user settings cache (useful for testing)
 */
export const clearUserSettingsCache = () => {
  cachedUserSettings = null;
  cacheTimestamp = null;
  settingsPromise = null;
};
```

## MDS Client Setup

### Standard MDS Initialization

```javascript
// src/services/mds-client.js
import { init, getMDTypeEntries } from '@climacell/mds-client-sdk';
import { fetcher } from '@climacell/client-modules/src/fetcher';

const MDS_CONFIG = {
  BASE_URL: 'https://storage.googleapis.com',
  PUBLIC_BUCKET: 'tomorrow-mds-public'
};

let mdsInitialized = false;
let initPromise = null;

/**
 * Initialize MDS client (call once in application lifecycle)
 * @returns {Promise<void>}
 */
export const initializeMDS = async () => {
  if (mdsInitialized) {
    return;
  }

  if (initPromise) {
    return initPromise;
  }

  initPromise = init({
    fetcher,
    baseUrl: MDS_CONFIG.BASE_URL,
    bucket: MDS_CONFIG.PUBLIC_BUCKET,
  });

  await initPromise;
  mdsInitialized = true;
  initPromise = null;
};

/**
 * Fetch MDS metadata entries with initialization
 * @param {Object} params - MDS query parameters
 * @returns {Promise<Object>} MDS metadata response
 */
export const fetchMDSEntries = async (params) => {
  await initializeMDS();
  return await getMDTypeEntries(params);
};
```

### Transforming MDS Data

Pass the raw MDS response directly to the SDK mappers from `@climacell/mds-saas-ui-sdk`. Do not manually extract or transform the response — the mappers handle the `general availability` / `release candidate` structure internally.

```javascript
import { mapMetadata, mapColorMapPresets } from '@climacell/mds-saas-ui-sdk';
import { fetchMDSEntries } from './mds-client';

const [rawMetadata, rawColorMaps] = await Promise.all([
  fetchMDSEntries({ typeName: 'saas-ui' }),
  fetchMDSEntries({ typeName: 'color-map-presets' }),
]);

const colorMaps = mapColorMapPresets({ colorMapPresets: rawColorMaps, isRc: false });
const metadata = mapMetadata({ metadata: rawMetadata, colorMaps, isRc: false });
```

See the [MDS Parameter Metadata Guide](MDS_PARAMETER_METADATA_GUIDE.md) for full mapper API reference and output structure.



## Usage Examples

### Implementing Feature-Specific Services

Reference these shared patterns in your feature-specific guides:

```javascript
// Example: Using shared patterns in a weather service
import { makeAuthenticatedRequest } from './shared/auth';
import { getUserSettings } from './shared/user-settings';

export const fetchWeatherData = async (lat, lng) => {
  // Use shared authentication pattern
  const endpoint = `https://api.tomorrow.io/v4/weather/realtime?location=${lat},${lng}`;
  return await makeAuthenticatedRequest(endpoint);
};

export const getWeatherWithUserUnits = async (lat, lng) => {
  // Use shared user settings pattern
  const [weatherData, userSettings] = await Promise.all([
    fetchWeatherData(lat, lng),
    getUserSettings()
  ]);
  
  // Apply user unit preferences...
  return processWeatherData(weatherData, userSettings.units);
};
```

### Cross-Reference from Feature Guides

In feature-specific guides, reference this shared guide instead of duplicating code:

```markdown
## Authentication Setup

See [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#authentication-service) for standard authentication patterns.

## User Settings Integration

See [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#user-settings-service) for user settings fetch and caching patterns.
```
