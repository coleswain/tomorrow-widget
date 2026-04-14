# Widget Development Workflow Guide

This guide covers the complete development process, testing, deployment, and best practices for Tomorrow.io widgets.

**Prerequisites**: Complete `WIDGET_DEVELOPMENT_TEMPLATE.md` first, then create implementation plan using `WIDGET_IMPLEMENTATION_PLAN_TEMPLATE.md` and wait for approval.

## Development Process

### Phase 0: Planning & Approval ✅ (Prerequisites Complete)

**This phase should be completed before using this workflow guide:**

1. ✅ **Widget requirements defined** - `WIDGET_DEVELOPMENT_TEMPLATE.md` filled out
2. ✅ **Implementation plan created** - Using `WIDGET_IMPLEMENTATION_PLAN_TEMPLATE.md`  
3. ✅ **Plan approved** - Ready to begin development
4. ✅ **Feedback addressed** - All requirements clarified

**Now proceed with development phases below.**

### Phase 1: Core Setup & Structure

**Reference**: See `WIDGET_TECHNICAL_SETUP.md` for detailed technical setup guidance.

#### Host Capabilities Check

**Prerequisites:** MCP tools require npm authentication. Run `npm install` first (see README.md for details).

Before starting implementation:
1. Use `list_host_capabilities` MCP tool to see all available capabilities
2. Note which are `required: true` vs optional
3. Use `get_host_capabilities` to read full documentation for each
4. Plan implementation of required capabilities into your architecture

```bash
# 1. Set up dependencies
npm install

# 2. Set widget name in package.json (use kebab-case)
{
  "name": "your-widget-name", // Must match your widget purpose
}

# 3. Create basic component structure
mkdir src/components/your-widget
touch src/components/your-widget/your-widget.jsx
touch src/components/your-widget/your-widget.module.scss
```

**Key Tasks:**
- Set up project dependencies and basic component structure
- Implement main widget component with props handling from host
- Create basic layout without styling (styling comes in Phase 3)

### Phase 2: Data & Functionality

**Reference**: For API integration patterns, query mcp tool - builders api discovery with concepts like "weather data integration", "user account management", or "location services"

```jsx
// 1. Create API services first
// src/services/weather-api.js
export const fetchWeatherData = async (lat, lng) => {
  // Implementation - see API integrations guide for patterns
};

// 2. Create custom hooks
// src/hooks/use-weather-data.js
export const useWeatherData = (lat, lng) => {
  // Implementation - follow hook patterns from technical setup
};

// 3. Integrate with main component
import { useWeatherData } from '../hooks/use-weather-data';
```

**Key Tasks:**
- Implement API services and data fetching
- Add custom hooks for data management  
- Integrate with required external services (Tomorrow.io API, etc.)
- Add feature flag verification if needed

### Utilizing @climacell/widgets-toolkit

The `@climacell/widgets-toolkit` is a helper package containing reusable utilities for common widget functionality. When building features that are generic and likely needed across multiple widgets, check this package first—it may already have a pre-built implementation (e.g., location data fetching, state management helpers, development tools).

**Note**: This is different from the mcp-widgets-dev MCP server which documents host capabilities. The toolkit provides the actual implementation code (functions, hooks, utilities) you import and use in your widget.

For available features, when to use each feature, usage examples, and Response structure, refer to the **Features** section in the toolkit README: `node_modules/@climacell/widgets-toolkit/README.md`

### Phase 3: UI & Styling

**Reference**: See `WIDGET_STYLING_GUIDE.md` for comprehensive styling guidance and design system usage.

```scss
// 1. Apply container queries for responsiveness (see styling guide for details)
.root {
  container-type: inline-size;
  
  @container (max-width: 359px) {
    // Small layout - see styling guide for patterns
  }
  
  @container (min-width: 460px) {
    // Large layout - see styling guide for patterns
  }
}

// 2. Use climacell design system (see styling guide for complete reference)
background-color: var(--bg-1);
color: var(--content-1);
font-family: var(--font-brand);
```

**Key Tasks:**
- Apply climacell design system styling
- Implement responsive design with container queries (NOT screen-based)
- Add loading states and polish interactions
- Match Figma design specifications exactly

### Phase 4: Testing & Deployment

```bash
# 1. Run tests (if implemented)
npm test

# 2. Check project setup
npm run test-access

# 3. Deploy to production
npm run deploy

# 4. Test in Sandbox
# Visit https://app.tomorrow.io/sandbox
```

**Key Tasks:**
- Add comprehensive tests for components, services, and hooks
- Validate against Figma design specifications
- Deploy and test in Sandbox
- Verify responsive behavior across all container breakpoints
- Ensure no console errors or warnings

## Testing Strategy

### Component Testing
```jsx
// src/components/__tests__/your-widget.test.jsx
import { render, screen } from '@testing-library/react';
import { YourWidget } from '../your-widget/your-widget';

describe('YourWidget', () => {
  it('renders without crashing', () => {
    render(<YourWidget />);
    expect(screen.getByRole('main')).toBeInTheDocument();
  });
  
  it('handles loading state', () => {
    render(<YourWidget />);
    expect(screen.getByText('Loading...')).toBeInTheDocument();
  });
});
```

### Service Testing
```jsx
// src/services/__tests__/weather-api.test.js
import { fetchWeatherData } from '../weather-api';

// Mock the SDK
jest.mock('@climacell/widgets-sdk', () => ({
  default: {
    host: {
      getAccessToken: () => 'mock-token'
    }
  }
}));

describe('fetchWeatherData', () => {
  beforeEach(() => {
    global.fetch = jest.fn();
  });
  
  it('fetches weather data successfully', async () => {
    global.fetch.mockResolvedValueOnce({
      ok: true,
      json: async () => ({ temperature: 20 })
    });
    
    const result = await fetchWeatherData(40.7128, -74.0060);
    expect(result.temperature).toBe(20);
  });
});
```

### Hook Testing
```jsx
// src/hooks/__tests__/use-weather-data.test.js
import { renderHook, waitFor } from '@testing-library/react';
import { useWeatherData } from '../use-weather-data';

jest.mock('../services/weather-api');

describe('useWeatherData', () => {
  it('loads weather data', async () => {
    const { result } = renderHook(() => useWeatherData(40.7128, -74.0060));
    
    expect(result.current.loading).toBe(true);
    
    await waitFor(() => {
      expect(result.current.loading).toBe(false);
    });
    
    expect(result.current.data).toBeDefined();
  });
});
```

## Deployment Process

### Pre-Deployment Checklist
- [ ] Implementation plan was approved before development
- [ ] Widget name set in package.json
- [ ] All placeholder text removed
- [ ] Responsive design tested at all breakpoints
- [ ] Error states handled gracefully (let errors bubble up)
- [ ] Loading states implemented
- [ ] No console errors in browser
- [ ] Project setup verified with `npm run test-access`

### Deploy to Production
```bash
# 1. Verify project setup first
npm run test-access

# 2. Deploy using the provided script
npm run deploy

# The script will:
# 1. Build the widget
# 2. Upload to production environment
```

### Testing in Sandbox
1. **Navigate to Sandbox**: https://app.tomorrow.io/sandbox
2. **Find your widget** in the widget list
3. **Test functionality**:
   - Test all user interactions
   - Test responsive behavior by resizing
   - Test with different data inputs
   - Test error scenarios (network issues, invalid data)

## Best Practices

### Code Organization
```
src/
├── components/
│   ├── app.jsx                    # Keep simple, just render main widget
│   ├── your-widget/               # Main widget logic
│   ├── shared/                    # Reusable components
│   └── ui/                        # Basic UI components
├── hooks/                         # One hook per major feature
├── services/                      # One service per API/data source
├── utils/                         # Pure functions, transformers
└── constants/                     # Configuration, enums
```

### Performance Guidelines

#### Minimize Re-renders
```jsx
// Use useMemo for expensive calculations
const expensiveValue = useMemo(() => {
  return heavyCalculation(data);
}, [data]);

// Use useCallback for event handlers
const handleClick = useCallback((id) => {
  onItemClick(id);
}, [onItemClick]);
```

#### Efficient Data Fetching
```jsx
// Cache API responses when possible
const fetchWithCache = async (key, fetcher) => {
  if (cache.has(key)) {
    return cache.get(key);
  }
  
  const result = await fetcher();
  cache.set(key, result);
  return result;
};
```

#### Container Query Optimization
```scss
// Group related styles in single container query
@container (max-width: 359px) {
  .card {
    padding: 8px;
    border-radius: 4px;
    font-size: 12px;
  }
  
  .button {
    height: var(--controls-height-small);
  }
}
```

### Error Handling Best Practices

#### Service Layer
```jsx
// Provide descriptive error messages
export const fetchWeatherData = async (lat, lng) => {
  try {
    const response = await fetch(apiUrl);
    if (!response.ok) {
      throw new Error(`Weather API returned ${response.status}: ${response.statusText}`);
    }
    return await response.json();
  } catch (error) {
    // Add context to help debugging
    throw new Error(`Failed to fetch weather data for ${lat},${lng}: ${error.message}`);
  }
};
```

#### Component Layer
```jsx
// Let errors bubble up, but provide loading states
const WeatherDisplay = ({ lat, lng }) => {
  const { data, loading } = useWeatherData(lat, lng);
  
  if (loading) {
    return <LoadingState message="Loading weather data..." />;
  }
  
  // Don't handle errors here - let them bubble to container
  return <WeatherCard data={data} />;
};
```

### Accessibility Guidelines

#### Semantic HTML
```jsx
// Use proper HTML semantics
<main className={styles.widget}>
  <header className={styles.header}>
    <h1>Weather Forecast</h1>
  </header>
  
  <section className={styles.content}>
    <article className={styles.currentWeather}>
      {/* Content */}
    </article>
  </section>
</main>
```

#### ARIA Labels
```jsx
// Add aria-labels for screen readers
<button 
  aria-label="Search for location"
  onClick={handleSearch}
>
  <SearchIcon />
</button>

<div 
  role="status" 
  aria-live="polite"
  aria-label={loading ? "Loading weather data" : "Weather data loaded"}
>
  {loading ? <LoadingState /> : <WeatherData />}
</div>
```

### Security Considerations

#### API Token Handling
```jsx
// ✅ Good: Always get tokens from SDK
const accessToken = sdk.host.getAccessToken();

// ❌ Bad: Never hardcode tokens
const accessToken = 'hardcoded-token';
```

#### Input Validation
```jsx
// Validate user inputs
const validateCoordinates = (lat, lng) => {
  if (typeof lat !== 'number' || lat < -90 || lat > 90) {
    throw new Error('Invalid latitude');
  }
  if (typeof lng !== 'number' || lng < -180 || lng > 180) {
    throw new Error('Invalid longitude');
  }
};
```

## Development Rules

### ✅ Always DO:
- Create and get approval for implementation plan before coding
- Use container queries for responsive design
- Set proper widget name in package.json
- Follow climacell design system
- Let errors bubble up to container
- Test in sandbox before considering complete
- Use semantic HTML and proper ARIA labels
- Cache API responses when appropriate
- Provide loading states for async operations
- Run `npm run test-access` before deployment

### ❌ Never DO:
- Start development without an approved implementation plan
- Modify `index.jsx`
- Modify files in `scripts/` folder
- Use screen-based media queries for widget responsiveness  
- Implement error UI components in widgets
- Hardcode API tokens or sensitive data
- Use non-climacell colors, fonts, or icons
- Create widgets that don't work in sandbox
- Skip testing responsive behavior
- Deploy without verifying project setup first

## Local development

Use `dev-host.config.js` for a realistic host during local work:
- Adjust `DEV_CONFIG.availableProps` or select a `DEV_CONFIG.testScenarios` preset to emulate host-passed props.
- Keep production code reading tokens via `sdk.host.*`; the dev host only supplies local values.

## Troubleshooting

### Common Issues

#### Widget Not Appearing in AI Studio
1. Check widget.config.json file
2. Verify deployment completed successfully
3. Check browser console for errors
4. Ensure widget follows SDK lifecycle pattern

#### Responsive Design Issues
1. Verify `container-type: inline-size` is set
2. Test all breakpoints (Small: <360px, Medium: 360-459px, Large: ≥460px)
3. Check for conflicting CSS that might override container queries
4. Ensure no hardcoded dimensions

#### API Integration Problems
1. Verify SDK token access: `sdk.host.getAccessToken()`
2. Check API endpoints and parameters
3. Verify error handling doesn't swallow useful information
4. Test with network throttling/failures

#### Styling Issues
1. Ensure all colors use climacell variables
2. Verify font-family is set to `var(--font-brand)`
3. Check for white backgrounds or hardcoded colors

### Debug Commands
```bash
# Check project setup and access
npm run test-access

# Build locally to check for errors
npm run build

# Run tests to catch issues
npm test

# Check for console errors in browser developer tools
``` 
