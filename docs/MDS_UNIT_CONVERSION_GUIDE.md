# MDS Unit Conversion Guide

This guide focuses on integrating Tomorrow.io's MDS (Metadata Service) parameter metadata with user settings to enable dynamic unit conversion in widgets.

**For the full metadata mapper reference, see [MDS Parameter Metadata Guide](MDS_PARAMETER_METADATA_GUIDE.md).**
**For user settings integration, see [User Settings Integration Guide](USER_SETTINGS_INTEGRATION_GUIDE.md).**
**For shared MDS patterns, see [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#mds-client-setup).**

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [MDS Integration](#mds-integration)
3. [Unit Conversion System](#unit-conversion-system)
4. [Implementation Examples](#implementation-examples)

## Prerequisites

### Required Dependencies

```json
{
  "@climacell/mds-client-sdk": "^1.0.0",
  "@climacell/mds-saas-ui-sdk": "latest",
  "@climacell/widgets-sdk": "latest"
}
```

### Environment Setup

Ensure your widget has access to:
- MDS public bucket (`https://storage.googleapis.com/tomorrow-mds-public`)
- Widget SDK access token via `sdk.host.getAccessToken()`

## MDS Integration

### Fetching and Transforming Parameter Metadata

Use `@climacell/mds-saas-ui-sdk` to transform raw MDS data into UI-ready metadata. See the [MDS Parameter Metadata Guide](MDS_PARAMETER_METADATA_GUIDE.md) for full mapper documentation.

```javascript
// src/services/parameter-metadata.js
import { fetchMDSEntries } from './mds-client';
import { mapMetadata, mapColorMapPresets } from '@climacell/mds-saas-ui-sdk';

let cachedMetadata = null;

export const getParameterMetadata = async () => {
  if (cachedMetadata) return cachedMetadata;

  const [rawMetadata, rawColorMaps] = await Promise.all([
    fetchMDSEntries({ typeName: 'saas-ui' }),
    fetchMDSEntries({ typeName: 'color-map-presets' }),
  ]);

  const colorMaps = mapColorMapPresets({
    colorMapPresets: rawColorMaps,
    isRc: false,
  });

  cachedMetadata = mapMetadata({
    metadata: rawMetadata,
    colorMaps,
    isRc: false,
  });

  return cachedMetadata;
};

export const getParameterInfo = async (parameterKey) => {
  const metadata = await getParameterMetadata();
  return metadata[parameterKey] || null;
};
```

### Using Parameter Metadata

```javascript
// In your component or hook
import { getParameterMetadata } from '../services/parameter-metadata';

const useParameterMetadata = () => {
  const [metadata, setMetadata] = useState({});
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const loadMetadata = async () => {
      setLoading(true);
      const data = await getParameterMetadata();
      setMetadata(data);
      setLoading(false);
    };

    loadMetadata();
  }, []);

  return { metadata, loading };
};

// Access parameter properties
const parameter = metadata['temperature'];
// Returns: { shortName: "Temperature", defaultUnit: "C", unitType: "temperature", ... }
```

## Unit Conversion System

### Core Conversion Functions

```javascript
// src/services/unit-conversion.js

export const convertParameterValue = (value, unitType, fromUnit, toUnit) => {
  if (value === null || value === undefined || isNaN(value)) {
    return value;
  }

  if (fromUnit === toUnit) {
    return value;
  }

  switch (unitType) {
    case 'temperature':
      return convertTemperature(value, fromUnit, toUnit);
    case 'speed':
      return convertSpeed(value, fromUnit, toUnit);
    case 'pressure':
      return convertPressure(value, fromUnit, toUnit);
    case 'distance':
      return convertDistance(value, fromUnit, toUnit);
    default:
      return value;
  }
};

// Temperature conversion
const convertTemperature = (value, fromUnit, toUnit) => {
  let celsius;
  switch (fromUnit) {
    case 'C': celsius = value; break;
    case 'F': celsius = (value - 32) * 5 / 9; break;
    default: return value;
  }

  switch (toUnit) {
    case 'C': return celsius;
    case 'F': return celsius * 9 / 5 + 32;
    default: return value;
  }
};

// Speed conversion
const convertSpeed = (value, fromUnit, toUnit) => {
  const toMeterPerSecond = {
    'm/s': 1,
    'kph': 1 / 3.6,
    'km/h': 1 / 3.6,
    'mph': 0.44704,
    'knots': 0.514444
  };

  if (!toMeterPerSecond[fromUnit] || !toMeterPerSecond[toUnit]) {
    return value;
  }

  const meterPerSecond = value * toMeterPerSecond[fromUnit];
  return meterPerSecond / toMeterPerSecond[toUnit];
};

// Pressure conversion
const convertPressure = (value, fromUnit, toUnit) => {
  const toHectoPascal = {
    'hPa': 1,
    'Pa': 0.01,
    'inHg': 33.8639
  };

  if (!toHectoPascal[fromUnit] || !toHectoPascal[toUnit]) {
    return value;
  }

  const hectoPascal = value * toHectoPascal[fromUnit];
  return hectoPascal / toHectoPascal[toUnit];
};

// Distance conversion
const convertDistance = (value, fromUnit, toUnit) => {
  const toMeters = {
    'm': 1,
    'km': 1000,
    'mi': 1609.344,
    'ft': 0.3048
  };

  if (!toMeters[fromUnit] || !toMeters[toUnit]) {
    return value;
  }

  const meters = value * toMeters[fromUnit];
  return meters / toMeters[toUnit];
};
```

### User-Aware Unit Conversion

```javascript
// src/services/user-unit-conversion.js
import { convertParameterValue } from './unit-conversion';
import { getUserSettings } from './shared/user-settings';

// Convert value to user's preferred unit
export const convertToUserUnit = async (value, parameterInfo, userSettings = null) => {
  const settings = userSettings || await getUserSettings();

  const unitType = parameterInfo.unitType;
  const originalUnit = parameterInfo.defaultUnit;
  const preferredUnit = settings.units[unitType] || originalUnit;

  if (originalUnit === preferredUnit || unitType === 'unknown') {
    return { value, unit: preferredUnit };
  }

  const convertedValue = convertParameterValue(value, unitType, originalUnit, preferredUnit);
  return { value: convertedValue, unit: preferredUnit };
};

// Convert array of values
export const convertArrayToUserUnits = async (values, parameterInfo, userSettings = null) => {
  if (!Array.isArray(values)) return values;

  const settings = userSettings || await getUserSettings();
  const unitType = parameterInfo.unitType;
  const originalUnit = parameterInfo.defaultUnit;
  const preferredUnit = settings.units[unitType] || originalUnit;

  if (originalUnit === preferredUnit || unitType === 'unknown') {
    return values;
  }

  return values.map(value =>
    convertParameterValue(value, unitType, originalUnit, preferredUnit)
  );
};

// Convert entire data object with multiple parameters
export const convertDataObjectToUserUnits = async (dataObject, parameterMetadata, userSettings = null) => {
  const settings = userSettings || await getUserSettings();
  const convertedData = {};

  for (const [paramKey, value] of Object.entries(dataObject)) {
    const parameter = parameterMetadata[paramKey];

    if (!parameter) {
      convertedData[paramKey] = value;
      continue;
    }

    const { value: convertedValue } = await convertToUserUnit(value, parameter, settings);
    convertedData[paramKey] = convertedValue;
  }

  return convertedData;
};
```

## Implementation Examples

### 1. Weather Data Conversion

```javascript
// src/components/weather-display.jsx
import { useParameterMetadata } from '../hooks/use-parameter-metadata';
import { convertToUserUnit } from '../services/user-unit-conversion';
import { getUserSettings } from '../services/shared/user-settings';

const WeatherDisplay = ({ weatherData }) => {
  const { metadata } = useParameterMetadata();
  const [convertedData, setConvertedData] = useState(null);

  useEffect(() => {
    const convertWeatherData = async () => {
      if (!weatherData || !metadata.temperature) return;

      const userSettings = await getUserSettings();

      const { value: temp, unit: tempUnit } = await convertToUserUnit(
        weatherData.temperature,
        metadata.temperature,
        userSettings
      );

      const { value: wind, unit: windUnit } = await convertToUserUnit(
        weatherData.windSpeed,
        metadata.windSpeed,
        userSettings
      );

      setConvertedData({
        temperature: `${temp.toFixed(metadata.temperature.shortPrecision)}${tempUnit}`,
        windSpeed: `${wind.toFixed(metadata.windSpeed.shortPrecision)} ${windUnit}`
      });
    };

    convertWeatherData();
  }, [weatherData, metadata]);

  if (!convertedData) return <div>Loading...</div>;

  return (
    <div>
      <div>Temperature: {convertedData.temperature}</div>
      <div>Wind Speed: {convertedData.windSpeed}</div>
    </div>
  );
};
```

### 2. Chart Data Conversion

```javascript
// src/hooks/use-chart-data.js
import { convertArrayToUserUnits } from '../services/user-unit-conversion';

export const useChartData = (rawData, parameterKey) => {
  const { metadata } = useParameterMetadata();
  const [chartData, setChartData] = useState(null);

  useEffect(() => {
    const convertChartData = async () => {
      if (!rawData || !metadata[parameterKey]) return;

      const parameter = metadata[parameterKey];
      const userSettings = await getUserSettings();

      const convertedValues = await convertArrayToUserUnits(
        rawData.values,
        parameter,
        userSettings
      );

      const userUnit = userSettings.units[parameter.unitType] || parameter.defaultUnit;

      setChartData({
        values: convertedValues,
        unit: userUnit,
        label: `${parameter.shortName} (${userUnit})`,
        color: parameter.color
      });
    };

    convertChartData();
  }, [rawData, parameterKey, metadata]);

  return chartData;
};
```

### 3. Dynamic Parameter Lists

```javascript
// src/components/parameter-selector.jsx
const ParameterSelector = ({ selectedParams, onParamChange }) => {
  const { metadata } = useParameterMetadata();
  const [userSettings, setUserSettings] = useState(null);

  useEffect(() => {
    getUserSettings().then(setUserSettings);
  }, []);

  const enrichedParams = useMemo(() => {
    if (!userSettings) return {};

    return Object.entries(metadata).reduce((acc, [key, param]) => {
      const userUnit = userSettings.units[param.unitType] || param.defaultUnit;

      acc[key] = {
        ...param,
        displayLabel: `${param.shortName} (${userUnit})`,
        userUnit,
        hasConversion: userUnit !== param.defaultUnit
      };

      return acc;
    }, {});
  }, [metadata, userSettings]);

  return (
    <div>
      {Object.entries(enrichedParams).map(([key, param]) => (
        <label key={key}>
          <input
            type="checkbox"
            checked={selectedParams.includes(key)}
            onChange={() => onParamChange(key)}
          />
          {param.displayLabel}
        </label>
      ))}
    </div>
  );
};
```

### 4. Utility Functions

```javascript
// src/utils/parameter-utils.js

// Get user's preferred unit for a parameter
export const getPreferredUnit = (parameter, userSettings) => {
  return userSettings?.units?.[parameter.unitType] || parameter.defaultUnit;
};

// Check if conversion is needed
export const needsConversion = (parameter, userSettings) => {
  const userUnit = getPreferredUnit(parameter, userSettings);
  return parameter.unitType !== 'unknown' && userUnit !== parameter.defaultUnit;
};

// Format value with appropriate precision
export const formatParameterValue = (value, parameter, precision = null) => {
  if (value === null || value === undefined) return '-';

  const digits = precision ?? parameter.shortPrecision ?? parameter.precision ?? 1;
  return typeof value === 'number' ? value.toFixed(digits) : value;
};

// Create display string with unit
export const formatParameterDisplay = async (value, parameter, userSettings = null) => {
  const settings = userSettings || await getUserSettings();
  const { value: convertedValue, unit } = await convertToUserUnit(value, parameter, settings);
  const formattedValue = formatParameterValue(convertedValue, parameter);

  return `${formattedValue} ${unit}`;
};
```

---

This guide provides the foundation for dynamic unit conversion using MDS metadata and user preferences. For complete user settings integration, see the [User Settings Integration Guide](USER_SETTINGS_INTEGRATION_GUIDE.md).
