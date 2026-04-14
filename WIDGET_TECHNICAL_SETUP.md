# Widget Technical Setup Guide

This guide covers the technical foundation for building Tomorrow.io Platform widgets: dependencies, project structure, and code architecture patterns.

**When to use**: Reference during Phase 1 (Core Setup) of the development workflow.

## Dependencies

### Additional Dependencies (add as needed)
- **Charts**: `"chart.js": "^4.4.0", "react-chartjs-2": "^5.2.0", "chartjs-adapter-date-fns": "^3.0.0"`
- **Date handling**: `"date-fns": "^2.30.0"`
- **Maps**: `"mapbox-gl": "^3.0.0"`
- **MDS integration**: `"@climacell/mds-client-sdk": "^1.0.0"`, `"@climacell/mds-saas-ui-sdk": "latest"`
- **User settings**: `"@climacell/client-modules": "^3.11.10"`

## Project Structure

```
src/
├── components/
│   ├── app.jsx                    # Main app component
│   ├── app.module.scss           # App styles
│   ├── {main-widget}/            # Primary widget component
│   ├── {feature-components}/     # Feature-specific components
│   └── loading-state/            # Loading state component
├── hooks/                        # Custom React hooks
├── services/                     # API services and data fetching
├── utils/                        # Utility functions
├── constants/                    # App constants
└── index.jsx                     # Entry point (DO NOT MODIFY)
```

## Code Architecture Patterns

### 1. App Component Pattern
```jsx
// src/components/app.jsx
import React from 'react';
import { ColumnStack, STACK_ALIGN } from '@climacell/ui-core';
import {MainWidget} from './{main-widget}/{main-widget}';
import styles from './app.module.scss';

/**
 * Main App component - receives props from host application
 * @param {Object} props - Props from host app via SDK lifecycle
 * @param {Object} location - Location object with coordinates and name
 * @param {string} startTime - Start time for data queries (ISO string)
 * @param {string} endTime - End time for data queries (ISO string)
 * @param {string} view - Current view/timeframe context
 */
function App({ location, startTime, endTime, view, ...otherProps }) {
  return (
    <div className={styles.root}>
      <ColumnStack align={STACK_ALIGN.CENTER}>
        <MainWidget 
          location={location}
          startTime={startTime}
          endTime={endTime}
          view={view}
          {...otherProps}
        />
      </ColumnStack>
    </div>
  );
}

export { App };
```

### 2. SDK Integration Pattern (DO NOT MODIFY)
```jsx
// src/index.jsx
import React from 'react';
import ReactDOM from 'react-dom/client';
import { StyledWrapper } from '@climacell/ui-core';
import sdk from '@climacell/widgets-sdk';
import pkg from './../package.json';
import { App } from './components/app';
import 'normalize.css';
import '@climacell/client-styles/main.scss';

sdk.init({ id: pkg.name });

sdk.lifecycle.onInit(({ context, rootElement }) => {
  const element = document.querySelector(rootElement);
  context.root = ReactDOM.createRoot(element);
});

sdk.lifecycle.onRender(({ context, ...props }) => {
  context.root.render(
    <StyledWrapper>
      <App {...props} />;
    </StyledWrapper>
  );
});

sdk.lifecycle.ready();
```

### 3. Custom Hook Pattern
```jsx
// src/hooks/use-{feature}.js
import { useState, useEffect, useCallback } from 'react';

export const useFeature = (dependencies) => {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      // Fetch logic here - let errors bubble up to container
      const result = await apiCall();
      setData(result);
    } finally {
      setLoading(false);
    }
  }, [dependencies]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  return { data, loading, refetch: fetchData };
};
```

### 4. Service Pattern
```jsx
// src/services/{service-name}.js
import sdk from '@climacell/widgets-sdk';

export const fetchData = async (params) => {
  const accessToken = sdk.host.getAccessToken();
  const response = await fetch(`{API_ENDPOINT}?jwt=${accessToken}`, {
    method: 'GET',
    headers: {
      'Accept': 'application/json',
    }
  });
  
  if (!response.ok) {
    throw new Error(`HTTP error! status: ${response.status}`);
  }
  
  return await response.json();
};
```

## Package.json Setup

1. **Set widget name**: Use kebab-case format matching your widget purpose
2. **Keep existing scripts**: `start`, `build`, `deploy`, `test-access`
3. **Add testing if needed**: Jest configuration for comprehensive testing

## Development Environment

### Files You Can Modify
- All files in `src/components/`, `src/hooks/`, `src/services/`, `src/utils/`
- `package.json` (dependencies and name only)
- Create new `.module.scss` files for styling

### Files You CANNOT Modify
- `src/index.jsx` - SDK integration entry point
- `scripts/` folder scripts - Deployment configuration
- Root configuration files (`vite.config.js`, `babel.config.cjs`, etc.)

## Error Handling Strategy

**Key Principle**: Let errors bubble up to the widget container

### ✅ DO:
```jsx
// Let errors propagate naturally
const fetchData = async () => {
  const response = await fetch(apiUrl); // Don't catch here
  return response.json();
};
```

### ❌ DON'T:
```jsx
// Don't implement error UI in widgets
const [error, setError] = useState(null); // Avoid this pattern
try {
  await fetchData();
} catch (err) {
  setError(err); // Container handles this
}
```

## Testing Setup

If your widget needs testing, add these dev dependencies:
```json
{
  "@testing-library/jest-dom": "^6.4.2",
  "@testing-library/react": "^16.3.0", 
  "@testing-library/user-event": "^14.5.2",
  "jest": "^29.7.0",
  "jest-environment-jsdom": "^29.7.0"
}
```

Create test files in:
- `src/components/__tests__/{component}.test.jsx`
- `src/services/__tests__/{service}.test.js`
- `src/hooks/__tests__/{hook}.test.js` 
