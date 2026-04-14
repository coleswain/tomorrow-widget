# User Settings Integration Guide

Comprehensive guide for integrating user-specific settings from Tomorrow.io's Accounts API, enabling personalized user experiences in widgets.

## Table of Contents

1. [Overview](#overview)
2. [API Endpoint & Authentication](#api-endpoint--authentication)
3. [Response Schemas](#response-schemas)
4. [Implementation](#implementation)
5. [Common Use Cases](#common-use-cases)
6. [Unit Conversion](#unit-conversion)
7. [Timezone Integration](#timezone-integration)

## Overview

The Accounts API `/users/me` endpoint provides comprehensive user details including:
- Unit preferences (temperature, speed, pressure, etc.)
- Timezone and time format preferences  
- UI theme and display preferences
- Notification settings
- Application state

**For shared service patterns, see [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#user-settings-service).**

## API Endpoint & Authentication

### Endpoint Details
- **Method**: `GET`
- **URL**: `https://api.tomorrow.io/v4/users/me`
- **Authentication**: JWT token via query parameter

### Authentication Pattern

**Reference**: See [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#authentication-service) for standard authentication patterns.

Quick example:
```javascript
import sdk from "@climacell/widgets-sdk";

const token = await sdk.host.getAccessToken();
const url = new URL('https://api.tomorrow.io/v4/users/me');
url.searchParams.append('jwt', token);
```

## Response Schemas

### Response Structure

```json
{
  "data": {
    "user": {
      // See detailed schemas below
    }
  }
}
```

### User Schema

```typescript
interface User {
  // Required fields
  id: string;
  firstName: string;
  lastName: string;
  accountId: string;
  email: string;
  isActive: boolean;
  role: 'account-admin' | 'collaborator' | 'lite-user' | 'root' | 
        'editor' | 'tomorrow-employee' | 'account-manager' | 'developer';
  
  // Optional fields
  phoneNumber?: string | null;
  features?: string[];
  jobTitle?: string;
  expiration?: string;
  onboardingStatus?: 'started' | 'completed';
  
  // Complex objects
  settings?: UserSettings;
  appState?: AppState | null;
  
  // Audit fields
  createdAt: string;
  updatedAt: string;
}
```

### User Settings Schema

**Key schema for widget personalization** - located at `data.user.settings`:

```typescript
interface UserSettings {
  // Unit preferences
  units?: {
    temperature?: 'C' | 'F';
    speed?: 'mph' | 'kph' | 'm/s' | 'm/hr' | 'knots' | 'beaufort';
    pressure?: 'hPa' | 'inHg';
    distance?: 'km' | 'mi';
    lightningDensity?: 'f/km2/5min' | 'f/mi2/5min';
    flowRate?: 'm3/s' | 'ft3/s';
    cloudHeight?: 'ft' | 'm';
    depth?: 'in' | 'cm';
    precipitationIntensity?: 'mm/hr' | 'in/hr';
    irradiance?: 'w/sqm' | 'btu/f2' | 'w/m2';
    lowLevelAltitude?: 'ft' | 'm';
  };
  
  // Display preferences
  windDirectionFormat?: 'degrees' | 'cardinal' | 'arrows';
  locationDisplayFormat?: 'ADDRESS' | 'DD' | 'DMS' | 'MGRS';
  timeFormat?: '12h' | '24h';
  timezone?: string;  // IANA timezone (e.g., 'America/New_York')
  timezoneAuto?: boolean;
  
  // Notification settings
  notificationsMuted?: {
    email?: boolean;
    sms?: boolean;
    pushNotification?: boolean;
    inAppNotification?: boolean;
    whatsapp?: boolean;
    reportsEmail?: boolean;
    dashboardDigestEmail?: boolean;
  };
  
  notificationsTypes?: any;
  isIgnoreNotificationsSchedule?: boolean;
}
```

### App State Schema

UI state information at `data.user.appState`:

```typescript
interface AppState {
  timelineExpansion?: 'MINIMIZED' | 'MAXIMIZED';
  timeframeMode?: 'LAST_WEEK' | 'LAST_WEEK_MINUTELY' | 'YESTERDAY' | 
                  'YESTERDAY_MINUTELY' | 'NOW' | 'TODAY' | 'TOMORROW' | 
                  'THIS_WEEK' | 'NEXT_WEEK' | 'ALL';
  location?: {
    id?: string;
    name?: string;
    geometry?: any;
  };
  mapMode?: 'LIGHT' | 'DARK' | 'SATELLITE';
  colorTheme?: 'light' | 'classic' | 'dark';
  selectedTier?: string;
}
```

## Implementation

### Basic Implementation

**Reference**: Use the shared service from [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#user-settings-service) for production code.

Simple example:
```javascript
import { getUserSettings } from './shared/user-settings';

// Get user settings with caching
const settings = await getUserSettings();

// Access specific preferences
const temperatureUnit = settings.units.temperature || 'C';
const timezone = settings.timezone || 'UTC';
const timeFormat = settings.timeFormat || '24h';
```

### Custom Implementation

If you need to implement your own service:

```javascript
async function fetchUserSettings() {
  const token = await sdk.host.getAccessToken();
  const url = new URL('https://api.tomorrow.io/v4/users/me');
  url.searchParams.append('jwt', token);
  
  const response = await fetch(url, {
    headers: { 'Content-Type': 'application/json' }
  });

  const data = await response.json();
  return data.data.user.settings || {};
}
```

## Common Use Cases

### 1. Unit-Aware Weather Display

```javascript
import { getUserSettings, getUnitPreference } from './shared/user-settings';

async function displayTemperature(tempInCelsius) {
  const tempUnit = await getUnitPreference('temperature');
  
  if (tempUnit === 'F') {
    const tempInF = (tempInCelsius * 9/5) + 32;
    return `${tempInF.toFixed(1)}°F`;
  } else {
    return `${tempInCelsius.toFixed(1)}°C`;
  }
}

async function displayWeatherData(weatherData) {
  const settings = await getUserSettings();
  
  return {
    temperature: await displayTemperature(weatherData.temperature),
    windSpeed: convertWindSpeed(weatherData.windSpeed, settings.units.speed),
    pressure: convertPressure(weatherData.pressure, settings.units.pressure)
  };
}
```

### 2. Theme-Aware UI

```javascript
async function applyUserTheme() {
  const settings = await getUserSettings();
  const theme = settings._raw.theme || 'classic';
  
  // Apply theme to widget
  document.body.setAttribute('data-color-theme', theme);
}
```

### 3. Time Format Display

```javascript
async function formatTime(dateTime) {
  const settings = await getUserSettings();
  const format = settings.timeFormat === '12h' ? 'h:mm a' : 'HH:mm';
  
  return format(new Date(dateTime), format);
}
```

## Unit Conversion

### Standard Unit Conversions

```javascript
export const convertTemperature = (value, fromUnit, toUnit) => {
  if (fromUnit === toUnit) return value;
  
  if (fromUnit === 'C' && toUnit === 'F') {
    return (value * 9/5) + 32;
  }
  if (fromUnit === 'F' && toUnit === 'C') {
    return (value - 32) * 5/9;
  }
  
  return value;
};

export const convertSpeed = (value, fromUnit, toUnit) => {
  const conversions = {
    'mph': { 'kph': 1.60934, 'm/s': 0.44704 },
    'kph': { 'mph': 0.621371, 'm/s': 0.277778 },
    'm/s': { 'mph': 2.23694, 'kph': 3.6 }
  };
  
  if (fromUnit === toUnit) return value;
  return value * (conversions[fromUnit]?.[toUnit] || 1);
};

export const convertPressure = (value, fromUnit, toUnit) => {
  if (fromUnit === toUnit) return value;
  
  if (fromUnit === 'hPa' && toUnit === 'inHg') {
    return value * 0.02953;
  }
  if (fromUnit === 'inHg' && toUnit === 'hPa') {
    return value * 33.8639;
  }
  
  return value;
};
```

### Dynamic Unit Conversion with User Preferences

```javascript
import { getUnitPreference } from './shared/user-settings';

export const convertToUserUnits = async (value, unitType, fromUnit) => {
  const userUnit = await getUnitPreference(unitType);
  
  if (!userUnit || fromUnit === userUnit) {
    return { value, unit: userUnit || fromUnit };
  }
  
  let convertedValue;
  switch (unitType) {
    case 'temperature':
      convertedValue = convertTemperature(value, fromUnit, userUnit);
      break;
    case 'speed':
      convertedValue = convertSpeed(value, fromUnit, userUnit);
      break;
    case 'pressure':
      convertedValue = convertPressure(value, fromUnit, userUnit);
      break;
    default:
      convertedValue = value;
  }
  
  return { value: convertedValue, unit: userUnit };
};

// Usage example
const { value: tempValue, unit: tempUnit } = await convertToUserUnits(25, 'temperature', 'C');
console.log(`${tempValue.toFixed(1)}°${tempUnit}`); // e.g., "77.0°F" or "25.0°C"
```

## Timezone Integration

For timezone utilities and date formatting, see [User Timezone Integration Guide](USER_TIMEZONE_INTEGRATION_GUIDE.md).

### Quick Timezone Usage

```javascript
import { getUserSettings } from './shared/user-settings';
import { formatDateInTimezone } from '../utils/timezone-utils';

async function displayLocalTime(utcDateTime) {
  const settings = await getUserSettings();
  const timezone = settings.timezone || 'UTC';
  const timeFormat = settings.timeFormat === '12h' ? 'h:mm a' : 'HH:mm';
  
  return formatDateInTimezone(utcDateTime, timezone, {
    hour: 'numeric',
    minute: '2-digit',
    hour12: settings.timeFormat === '12h'
  });
}
```



## Testing

### Mock User Settings for Testing

```javascript
// test-utils/mock-user-settings.js
export const mockUserSettings = {
  units: {
    temperature: 'F',
    speed: 'mph',
    pressure: 'inHg'
  },
  timezone: 'America/New_York',
  timeFormat: '12h',
  windDirectionFormat: 'cardinal'
};

// In tests
jest.mock('./shared/user-settings', () => ({
  getUserSettings: jest.fn().mockResolvedValue(mockUserSettings),
  getUnitPreference: jest.fn().mockImplementation((unitType) => 
    Promise.resolve(mockUserSettings.units[unitType])
  )
}));
```

---

This guide provides comprehensive coverage of user settings integration. For implementation details, reference the [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md) to avoid code duplication.
