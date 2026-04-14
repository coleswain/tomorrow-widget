# Guide: Using the Metadata Service (MDS) for Parameter Metadata

This guide explains how to fetch and transform weather parameter metadata from the Metadata Service (MDS) using the `@climacell/mds-saas-ui-sdk` mappers.

## Overview

The Metadata Service (MDS) provides detailed configuration and display properties for weather parameters. Instead of hardcoding parameter details like names, units, and chart settings, you can fetch them dynamically from MDS and transform them into a UI-friendly format using the official SDK mappers.

This guide covers:
- Fetching raw metadata via `@climacell/mds-client-sdk`
- Transforming it with `mapMetadata` and `mapColorMapPresets` from `@climacell/mds-saas-ui-sdk`
**For MDS client initialization details, see [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#mds-client-setup).**

## Setup

### Dependencies

```json
{
  "@climacell/mds-client-sdk": "^1.0.0",
  "@climacell/mds-saas-ui-sdk": "latest"
}
```

### Fetching Raw Metadata

Use `@climacell/mds-client-sdk` to fetch raw metadata from MDS. See the [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md#mds-client-setup) for the standard initialization pattern.

```javascript
import { fetchMDSEntries } from './services/mds-client';

// Fetch raw parameter metadata
const rawMetadata = await fetchMDSEntries({ typeName: 'saas-ui' });

// Fetch raw color map presets
const rawColorMaps = await fetchMDSEntries({ typeName: 'color-map-presets' });
```

## SDK Mappers

The `@climacell/mds-saas-ui-sdk` package provides two mapper functions that transform raw MDS data into structured, UI-ready objects.

### `mapColorMapPresets(options)`

Transforms raw color map preset data into a keyed object of color maps.

**Must be called before `mapMetadata`**, as its output is a required input.

```javascript
import { mapColorMapPresets } from '@climacell/mds-saas-ui-sdk';

const colorMaps = mapColorMapPresets({
  colorMapPresets: rawColorMaps, // Raw MDS response for color-map-presets
  isRc: false,                   // true to include Release Candidate data
  logger: console,               // Optional — logs errors for invalid entries
});
```

**Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `colorMapPresets` | object | Yes | Raw MDS response for the `color-map-presets` type |
| `isRc` | boolean | Yes | Whether to include Release Candidate entries (RC overrides GA) |
| `logger` | object | No | Logger with `error()` method |

**Returns:** An object keyed by color map name:

```javascript
{
  "temperature_colormap": {
    name: "temperature_colormap",
    gradients: {
      "default": {
        name: "default",
        anchors: [
          {
            value: 0,
            color: "#0000FF",
            opacity: 1,
            isVisible: true,
            label: "Cold",
            description: null
          },
          // ...more anchors
        ]
      }
    },
    isStepsType: false  // true for stepsFloor, stepsCeiling, or stepsRound types
  }
}
```

### `mapMetadata(options)`

Transforms raw MDS parameter metadata into a UI-friendly format, keyed by field name.

```javascript
import { mapMetadata } from '@climacell/mds-saas-ui-sdk';

const metadata = mapMetadata({
  metadata: rawMetadata,   // Raw MDS response for saas-ui
  colorMaps,               // Output of mapColorMapPresets
  isRc: false,             // true to include Release Candidate data
  logger: console,         // Optional
  iconHandler: (url) => `<img src="${url}" />`,  // Optional — transforms icon URLs
});

// Access by field name
console.log(metadata.temperature.shortName);   // "Temperature"
console.log(metadata.temperature.defaultUnit); // "C"
```

**Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `metadata` | object | Yes | Raw MDS response for the `saas-ui` type |
| `colorMaps` | object | Yes | Output from `mapColorMapPresets` |
| `isRc` | boolean | Yes | Whether to include Release Candidate entries (RC overrides GA) |
| `logger` | object | No | Logger with `error()` method |
| `iconHandler` | function | No | `(url: string) => string` — transforms icon URLs (e.g., wrap in `<img>` or `<svg>` tag) |

## Complete Service Example

```javascript
// src/services/parameter-metadata.js
import { init, getMDTypeEntries } from '@climacell/mds-client-sdk';
import { mapMetadata, mapColorMapPresets } from '@climacell/mds-saas-ui-sdk';
import { fetcher } from '@climacell/client-modules/src/fetcher';

const MDS_BASE_URL = 'https://storage.googleapis.com';
const MDS_PUBLIC_BUCKET = 'tomorrow-mds-public';

let cachedMetadata = null;
let cachePromise = null;

export async function getParameterMetadata(options = {}) {
  if (!options.forceRefresh && cachedMetadata) {
    return cachedMetadata;
  }

  if (!options.forceRefresh && cachePromise) {
    return cachePromise;
  }

  cachePromise = (async () => {
    // 1. Initialize MDS client
    await init({ fetcher, baseUrl: MDS_BASE_URL, bucket: MDS_PUBLIC_BUCKET });

    // 2. Fetch raw data
    const [rawMetadata, rawColorMaps] = await Promise.all([
      getMDTypeEntries({ typeName: 'saas-ui' }),
      getMDTypeEntries({ typeName: 'color-map-presets' }),
    ]);

    // 3. Transform with SDK mappers
    const colorMaps = mapColorMapPresets({
      colorMapPresets: rawColorMaps,
      isRc: false,
    });

    const metadata = mapMetadata({
      metadata: rawMetadata,
      colorMaps,
      isRc: false,
    });

    cachedMetadata = metadata;
    cachePromise = null;
    return metadata;
  })();

  return cachePromise;
}
```

### Usage

```javascript
const metadata = await getParameterMetadata();

// Access a parameter
const temp = metadata.temperature;
console.log(temp.shortName);    // "Temperature"
console.log(temp.defaultUnit);  // "C"
console.log(temp.chart?.type);  // "line"
console.log(temp.chart?.limits); // { min: -40, max: 50 }
```
