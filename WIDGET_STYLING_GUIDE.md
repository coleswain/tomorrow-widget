# Widget Styling Guide

This guide covers styling, responsive design, and the climacell design system for Tomorrow.io widgets.

## Container-Based Responsive Design

**Critical**: Widget responsive design is based on container size, NOT screen size.

### Breakpoints (From Figma Specifications)
- **Small**: `< 360px` (single column, minimal content)
- **Medium**: `360px - 459px` (can use 2 columns depending on content)
- **Large**: `≥ 460px` (maximum content, 2 column layout, can break into inner 2 columns)

### CSS Container Queries Implementation
```scss
// Enable container queries
.root {
  container-type: inline-size;
  
  // Base layout
  display: grid;
  grid-template-columns: 1fr;
  gap: 16px;
  
  // Small containers
  @container (max-width: 359px) {
    grid-template-columns: 1fr;
    padding: 8px;
    gap: 8px;
  }
  
  // Medium containers  
  @container (min-width: 360px) and (max-width: 459px) {
    grid-template-columns: 1fr 1fr; // Can use 2 columns
    padding: 12px;
    gap: 12px;
  }
  
  // Large containers
  @container (min-width: 460px) {
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    padding: 16px;
    gap: 16px;
  }
}
```

## SCSS Module Pattern

### Basic Module Structure
```scss
// component.module.scss
@use '@climacell/client-styles/colors';
@use '@climacell/client-styles/fonts';

.root {
  background-color: var(--bg-1);
  font-family: var(--font-brand);
  height: 100%;
  box-sizing: border-box;
  container-type: inline-size; // Enable container queries
}
```

### Component Responsive Patterns
```scss
// Responsive components
.card {
  background-color: var(--bg-1);
  border: 1px solid var(--border-1);
  border-radius: 8px;
  padding: 16px;
  
  @container (max-width: 359px) {
    padding: 8px;
    border-radius: 4px;
  }
  
  &:hover {
    background-color: var(--bg-2);
    border-color: var(--border-1);
  }
}

.button {
  height: var(--controls-height-default);
  font-weight: var(--font-weight-bold);
  border-radius: 4px;
  cursor: pointer;
  
  @container (max-width: 359px) {
    height: var(--controls-height-small);
    font-size: 12px;
  }
  
  @container (min-width: 460px) {
    height: var(--controls-height-large);
    font-size: 16px;
  }
}
```

## Climacell Design System

### Color System
```scss
// Background colors (use these, never white)
.app-background { background-color: var(--bg-1); }
.card-background { background-color: var(--bg-1); }
.hover-background { background-color: var(--bg-2); }
.secondary-background { background-color: var(--bg-3); }

// Text colors
.primary-text { color: var(--content-1); }
.secondary-text { color: var(--content-2); }
.tertiary-text { color: var(--content-3); }

// Border colors
.default-border { border: 1px solid var(--border-1); }
.subtle-border { border: 1px solid var(--border-2); }

// Action colors
.primary-action { background-color: var(--accent); }
.primary-action-hover { background-color: var(--accent-hover); }
```

### Typography
```scss
// Font family (always use this)
.text { font-family: var(--font-brand); }

// Font weights
.regular-text { font-weight: var(--font-weight-regular); }
.bold-text { font-weight: var(--font-weight-bold); }
.heavy-text { font-weight: var(--font-weight-heavy); } // Only 1 per page

// Font sizes (increment by 2px or 4px only)
.text-small { font-size: 12px; }    // Minimum
.text-default { font-size: 14px; }  // Default/baseline
.text-large { font-size: 16px; }
.text-title { font-size: 18px; }
.text-heading { font-size: 24px; }  // Maximum
```

### Component Patterns

#### Buttons
```scss
// Primary button (only 1 per page)
.primary-button {
  background-color: var(--accent);
  color: var(--always-white);
  border: none;
  
  &:hover {
    background-color: var(--accent-hover);
  }
}

// Secondary button
.secondary-button {
  background-color: var(--bg-3);
  color: var(--content-1);
  border: none;
  
  &:hover {
    background-color: var(--bg-4);
  }
}

// Tertiary button (with border)
.tertiary-button {
  background: transparent;
  color: var(--content-1);
  border: 1px solid var(--border-1);
  
  &:hover {
    background-color: var(--bg-4);
    border-color: var(--border-1);
  }
}

// Ghost button (no background)
.ghost-button {
  background: transparent;
  color: var(--content-1);
  border: none;
  
  &:hover {
    background-color: var(--bg-4);
  }
}
```

#### Form Elements
```scss
.input {
  height: var(--controls-height-default);
  background-color: var(--bg-3);
  color: var(--content-1);
  border: 1px solid transparent;
  border-radius: 4px;
  padding: 0 12px;
  
  &:hover {
    background-color: var(--bg-4);
  }
  
  &:focus {
    border-color: var(--accent);
    box-shadow: var(--box-shadow-focus);
  }
}
```

#### Cards & Containers
```scss
.card {
  background-color: var(--bg-1);
  border: 1px solid var(--border-1);
  border-radius: 8px;
  padding: 16px;
  
  &:hover {
    background-color: var(--bg-2);
  }
  
  // Don't change size on hover
  transition: background-color 0.2s ease;
}
```

### Icons
```scss
// Import and use climacell icons
@use '@climacell/client-icons';

.icon {
  fill: var(--content-2); // Default icon color
  width: var(--icon-size-default);
  height: var(--icon-size-default);
  
  &:hover {
    fill: var(--content-1);
  }
}

// Icon sizes
.icon-small { 
  width: var(--icon-size-small);
  height: var(--icon-size-small);
}

.icon-large {
  width: var(--icon-size-large);
  height: var(--icon-size-large);
}
```

### Layout & Spacing
```scss
// Use 4px increment spacing
:root {
  --spacing-xs: 4px;
  --spacing-sm: 8px;
  --spacing-md: 12px;
  --spacing-lg: 16px;
  --spacing-xl: 24px;
  --spacing-xxl: 32px;
}

// Default gaps
.grid-layout {
  display: grid;
  gap: var(--spacing-sm); // 8px default
}

.flex-layout {
  display: flex;
  gap: var(--spacing-xs); // 4px for inline elements
}
```


## Critical Rules

### ✅ Always DO:
- Use `container-type: inline-size` for responsive containers
- Use `@container` queries instead of `@media` queries
- Use `var(--bg-#)` for all backgrounds
- Use `var(--content-#)` for all text colors
- Use `var(--border-radius-#)` for all borders
- Use `var(--font-brand)` for all text
- Use `gap` for spacing in grid/flex layouts

### ❌ Never DO:
- Use `@media` queries for widget responsiveness
- Use white backgrounds (`#fff`, `rgb(255,255,255)`)
- Use hardcoded colors (hex, rgb values)
- Use `currentColor` in CSS
- Use non-climacell fonts or icons
- Create custom box-shadows (use `var(--box-shadow-*)`)
- Use `text-transform: uppercase`
- Use `:global` selector — widgets must not leak styles outside their CSS Module scope
- Use `html`, `body`, or `head` selectors — widgets are embedded in a host app and must not modify global page styles

> **Enforced by linter**: These rules are checked by stylelint (`npm run lint:css`) and will fail the build.

## Weather-Specific Components

### Weather Icons
```jsx
// Use climacell weather icons
import WeatherIcon from '@climacell/client-icons/weather/partly_cloudy_day.svg';

// Style weather icons
.weather-icon {
  width: var(--icon-size-large);
  height: var(--icon-size-large);
  // Don't change their colors - use as-is
}
```

### Severity Indicators
```scss
.severity-indicator {
  background-color: var(--bg-3);
  color: var(--content-2);
  
  &.severity-0 { border-left: 3px solid var(--severity-0); }
  &.severity-1 { border-left: 3px solid var(--severity-1); }
  &.severity-2 { border-left: 3px solid var(--severity-2); }
  &.severity-3 { border-left: 3px solid var(--severity-3); }
  &.severity-4 { border-left: 3px solid var(--severity-4); }
}
```

## Performance Considerations

### Efficient Container Queries
```scss
// Good: Combine related breakpoints
.component {
  @container (max-width: 359px) {
    // All small styles here
    grid-template-columns: 1fr;
    padding: 8px;
    font-size: 12px;
  }
}

// Avoid: Separate container queries for each property
```

### Minimize Style Recalculation
```scss
// Use transform for animations, not layout properties
.animated-element {
  transition: transform 0.2s ease;
  
  &:hover {
    transform: translateY(-2px); // Not margin-top
  }
}
``` 
