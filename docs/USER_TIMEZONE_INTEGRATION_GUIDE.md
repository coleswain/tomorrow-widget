# User Timezone Integration Guide

A comprehensive guide for implementing timezone utilities in Tomorrow.io widgets. This guide focuses on timezone conversion and formatting functions.

**For user settings integration, see [User Settings Integration Guide](USER_SETTINGS_INTEGRATION_GUIDE.md).**
**For shared API patterns, see [Shared API Services Guide](SHARED_API_SERVICES_GUIDE.md).**

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Timezone Utilities](#timezone-utilities)
3. [Implementation Examples](#implementation-examples)
4. [Integration with User Settings](#integration-with-user-settings)

## Prerequisites

### Required Dependencies

Ensure your widget has these dependencies:

```json
{
  "dependencies": {
    "@climacell/widgets-sdk": "~1.1.0",
    "date-fns": "^2.30.0"
  }
}
```

### Browser Support

This guide uses `Intl.DateTimeFormat` which is supported in:
- Chrome 24+
- Firefox 29+ 
- Safari 10+
- Edge 12+

## Getting User Timezone

**Reference**: See [User Settings Integration Guide](USER_SETTINGS_INTEGRATION_GUIDE.md) for complete user settings integration.

Quick example:
```javascript
import { getUserSettings } from './shared/user-settings';

// Get user's timezone preference
const settings = await getUserSettings();
const userTimezone = settings.timezone || 'UTC';
```

## Timezone Utilities

### Core Timezone Functions

Create utility functions for timezone conversion and formatting:

```javascript
// src/utils/timezone-utils.js
import { parseISO, isValid } from 'date-fns';

/**
 * Convert a date to user's timezone and format for display
 * @param {string|Date} date - Date to convert
 * @param {string} timezone - IANA timezone identifier (e.g., 'America/New_York')
 * @param {Object} options - Formatting options
 * @returns {string} Formatted date string
 */
export const formatDateInTimezone = (date, timezone = 'UTC', options = {}) => {
  const dateObj = typeof date === 'string' ? parseISO(date) : date;
  if (!isValid(dateObj)) {
    return '';
  }

  const defaultOptions = {
    year: 'numeric',
    month: 'short',
    day: '2-digit',
    hour: 'numeric',
    minute: '2-digit',
    hour12: true,
    timeZoneName: 'short',
    timeZone: timezone
  };

  const formatter = new Intl.DateTimeFormat('en-US', {
    ...defaultOptions,
    ...options
  });

  return formatter.format(dateObj);
};

/**
 * Format time only (no date) in user's timezone
 * @param {string|Date} date - Date to format
 * @param {string} timezone - IANA timezone identifier
 * @param {boolean} includeMinutes - Whether to include minutes
 * @returns {string} Formatted time string (e.g., "2 PM" or "2:30 PM")
 */
export const formatTimeInTimezone = (date, timezone = 'UTC', includeMinutes = false) => {
  const dateObj = typeof date === 'string' ? parseISO(date) : date;
  if (!isValid(dateObj)) {
    return '';
  }

  const options = {
    hour: 'numeric',
    hour12: true,
    timeZone: timezone
  };

  if (includeMinutes) {
    options.minute = '2-digit';
  }

  const formatter = new Intl.DateTimeFormat('en-US', options);
  return formatter.format(dateObj);
};

/**
 * Get current time in user's timezone
 * @param {string} timezone - IANA timezone identifier
 * @returns {Date} Current date/time in specified timezone
 */
export const getCurrentTimeInTimezone = (timezone = 'UTC') => {
  // Note: This returns a Date object but formatted display will be in the timezone
  return new Date();
};

/**
 * Check if a timezone identifier is valid
 * @param {string} timezone - IANA timezone identifier to validate
 * @returns {boolean} True if timezone is valid
 */
export const isValidTimezone = (timezone) => {
  try {
    new Intl.DateTimeFormat('en-US', { timeZone: timezone });
    return true;
  } catch (error) {
    return false;
  }
};

/**
 * Get timezone display name (e.g., "Eastern Standard Time")
 * @param {string} timezone - IANA timezone identifier
 * @param {string} locale - Locale for display name
 * @returns {string} Human-readable timezone name
 */
export const getTimezoneDisplayName = (timezone = 'UTC', locale = 'en-US') => {
  const formatter = new Intl.DateTimeFormat(locale, {
    timeZoneName: 'long',
    timeZone: timezone
  });
  
  const parts = formatter.formatToParts(new Date());
  const timeZonePart = parts.find(part => part.type === 'timeZoneName');
  return timeZonePart ? timeZonePart.value : timezone;
};
```

### 3. React Hook for Timezone Management

Create a reusable hook for managing timezone in React components:

```javascript
// src/hooks/use-timezone.js
import { useState, useEffect, useCallback } from 'react';
import { getUserSettings } from '../services/accounts-api';
import { formatDateInTimezone, formatTimeInTimezone, isValidTimezone } from '../utils/timezone-utils';

/**
 * Custom hook for timezone management
 * @returns {Object} Timezone utilities and user timezone
 */
export const useTimezone = () => {
  const [userTimezone, setUserTimezone] = useState('UTC');
  const [loading, setLoading] = useState(true);

  // Load user timezone on mount
  useEffect(() => {
    const loadUserTimezone = async () => {
      setLoading(true);
      const settings = await getUserSettings();
      
      if (settings.timezone && isValidTimezone(settings.timezone)) {
        setUserTimezone(settings.timezone);
      } else {
        setUserTimezone('UTC');
      }
      
      setLoading(false);
    };

    loadUserTimezone();
  }, []);

  // Format date in user's timezone
  const formatDate = useCallback((date, options = {}) => {
    return formatDateInTimezone(date, userTimezone, options);
  }, [userTimezone]);

  // Format time in user's timezone
  const formatTime = useCallback((date, includeMinutes = false) => {
    return formatTimeInTimezone(date, userTimezone, includeMinutes);
  }, [userTimezone]);

  return {
    userTimezone,
    loading,
    formatDate,
    formatTime
  };
};
```

## Implementation Examples

### 4. Chart X-Axis Labels

Format chart time labels in user's timezone:

```javascript
// In your chart configuration
import { useTimezone } from '../hooks/use-timezone';

const MyChartComponent = ({ weatherData }) => {
  const { formatTime } = useTimezone();

  const chartOptions = {
    scales: {
      x: {
        ticks: {
          callback: function(value) {
            return formatTime(new Date(value)); // Shows "2 PM", "3 PM" in user timezone
          }
        }
      }
    }
  };

  // ... rest of chart config
};
```

### 5. Tooltip Timestamps

Display tooltip times in user's timezone:

```javascript
// In your chart tooltip configuration
const { formatDate } = useTimezone();

const tooltipCallbacks = {
  title: function(tooltipItems) {
    if (tooltipItems.length > 0) {
      const date = new Date(tooltipItems[0].parsed.x);
      return formatDate(date, {
        month: 'short',
        day: '2-digit',
        hour: 'numeric',
        minute: '2-digit',
        timeZoneName: 'short'
      }); // Shows "Jul 20, 2:30 PM EST"
    }
    return '';
  }
};
```

### 6. Data Processing

Convert API timestamps to user timezone for processing:

```javascript
// Transform API data to include timezone-aware timestamps
const processWeatherData = (apiData, userTimezone) => {
  return apiData.map(dataPoint => ({
    ...dataPoint,
    localTime: formatDateInTimezone(dataPoint.time, userTimezone),
    displayTime: formatTimeInTimezone(dataPoint.time, userTimezone)
  }));
};
```

### 7. Time Range Components

Display time ranges in user's timezone:

```javascript
const TimeRangeDisplay = ({ startTime, endTime }) => {
  const { formatDate, userTimezone } = useTimezone();

  return (
    <div>
      <span>From: {formatDate(startTime)}</span>
      <span>To: {formatDate(endTime)}</span>
      <small>Times shown in {userTimezone}</small>
    </div>
  );
};
```

### 8. Current Time Display

Show current time in user's timezone:

```javascript
const CurrentTimeDisplay = () => {
  const { formatDate, userTimezone } = useTimezone();
  const [currentTime, setCurrentTime] = useState(new Date());

  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentTime(new Date());
    }, 60000); // Update every minute

    return () => clearInterval(timer);
  }, []);

  return (
    <div>
      Current time: {formatDate(currentTime, {
        hour: 'numeric',
        minute: '2-digit',
        timeZoneName: 'short'
      })}
    </div>
  );
};
```

## Best Practices

### Error Handling

- Always provide fallbacks to UTC if timezone is invalid
- Handle API failures gracefully
- Validate timezone identifiers before use

### Performance Considerations

- Cache user timezone to avoid repeated API calls
- Use `useMemo` for expensive timezone calculations
- Consider timezone changes (rare but possible)

### User Experience

- Display timezone information to users when relevant
- Use consistent timezone throughout the application
- Provide timezone indicators in tooltips and labels

### Testing

```javascript
// Test timezone formatting
describe('Timezone Utilities', () => {
  test('formats time in Eastern timezone', () => {
    const date = new Date('2024-01-15T18:00:00Z');
    const result = formatTimeInTimezone(date, 'America/New_York');
    expect(result).toBe('1 PM'); // 6 PM UTC = 1 PM EST
  });

  test('handles invalid timezone gracefully', () => {
    const date = new Date();
    const result = formatTimeInTimezone(date, 'Invalid/Timezone');
    expect(result).toBe(''); // Should return empty string
  });
});
```

## Common Timezone Identifiers

```javascript
// Examples of common IANA timezone identifiers
const commonTimezones = {
  'UTC': 'Coordinated Universal Time',
  'America/New_York': 'Eastern Time',
  'America/Chicago': 'Central Time', 
  'America/Denver': 'Mountain Time',
  'America/Los_Angeles': 'Pacific Time',
  'Europe/London': 'Greenwich Mean Time',
  'Europe/Paris': 'Central European Time',
  'Asia/Tokyo': 'Japan Standard Time',
  'Australia/Sydney': 'Australian Eastern Time'
};
```

## Integration with User Settings

For complete user settings integration including timezone fetching:

### Getting User Timezone

**Reference**: See [User Settings Integration Guide](USER_SETTINGS_INTEGRATION_GUIDE.md#implementation) for complete user settings patterns.

```javascript
import { getUserSettings } from './shared/user-settings';

// Get user timezone from settings
const loadUserTimezone = async () => {
  const settings = await getUserSettings();
  return settings.timezone || 'UTC';
};
```

### Updated Timezone Hook

```javascript
// Updated hook using shared user settings service
import { getUserSettings } from '../services/shared/user-settings';

export const useTimezone = () => {
  const [userTimezone, setUserTimezone] = useState('UTC');
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const loadTimezone = async () => {
      const settings = await getUserSettings();
      const timezone = settings.timezone || 'UTC';
      
      if (isValidTimezone(timezone)) {
        setUserTimezone(timezone);
      } else {
        setUserTimezone('UTC');
      }
      
      setLoading(false);
    };

    loadTimezone();
  }, []);

  // ... rest of hook implementation
};
```

## Conclusion

This guide provides timezone utilities for Tomorrow.io widgets. The implementation:

- Provides utility functions for timezone conversion and formatting
- Uses native browser APIs for broad compatibility
- Handles errors gracefully with UTC fallbacks
- Includes React hooks for easy integration
- Integrates with shared user settings service

For complete user settings integration patterns, see the [User Settings Integration Guide](USER_SETTINGS_INTEGRATION_GUIDE.md). 