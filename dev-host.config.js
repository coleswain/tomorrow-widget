import { getAccessToken } from 'virtual:access-token';

export const DEV_CONFIG = {
  host: {
    tokens: {
      getAccessToken,
      mapboxToken: 'pk.eyJ1IjoiY2xpbWFjZWxsIiwiYSI6ImNtaDM4MmZ2azFkOGQyanI0M2xlNTBpYWMifQ.pp_C6UwNeb7LHLAbQ5Lkgg',
      googleMapsKey: 'AIzaSyDmFBNimPCQmTD1yMUllWT5gmfx22rNV0o'
    }
  },
  availableProps: {
    locationIds: [],
    viewId: '',
    startTime: '',
    endTime: '',
    location: {
      name: '',
      geometry: { type: 'Point', coordinates: [0, 0] }
    },
  },
  testScenarios: {
    'SINGLE_LOCATION_3_DAYS': {
      name: 'Single Location - 3 Days',
      locationIds: ['5b080f93b801a20006aad811'],
      startTime: () => new Date().toISOString(),
      endTime: () => new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
      location: {
        name: 'Missouri Test',
        geometry: { type: 'Point', coordinates: [-92.04, 39.09] }
      }
    },

    'SINGLE_LOCATION_7_DAYS': {
      name: 'Single Location - 7 Days',
      locationIds: ['67ebebffae1635abdd59b329'],
      startTime: () => new Date().toISOString(),
      endTime: () => new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
      location: {
        name: 'Test Location',
        geometry: { type: 'Point', coordinates: [-118.24, 34.05] }
      }
    },

    'MULTI_LOCATION_3_DAYS': {
      name: 'Multiple Locations - 3 Days',
      locationIds: ['5b080f93b801a20006aad811', '64b80a88b32fd5b38b54bc83', '67ebebffae1635abdd59b329'],
      startTime: () => new Date().toISOString(),
      endTime: () => new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
      location: {
        name: 'Missouri Test',
        geometry: { type: 'Point', coordinates: [-92.04, 39.09] }
      }
    }
  }
};
