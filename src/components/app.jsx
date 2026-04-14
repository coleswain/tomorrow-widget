import { ColumnStack, STACK_ALIGN } from '@climacell/ui-core';
import AppIcon from '@climacell/client-icons/graphics/views/app.svg';
import styles from './app.module.scss';

/**
 * For more information about available props, use the `mcp-widgets-dev` MCP tools:
 * - `list_host_capabilities`: Lists all available host capabilities
 * - `get_host_capability`: Gets detailed documentation for a specific capability
 *
 * @param {Object} props
 * @param {{ name: string, geometry: GeoJSON.Geometry }} [props.location] - One of location, locationId, locationIds or viewId will be provided
 * @param {string} [props.locationId] - One of location, locationId, locationIds or viewId will be provided
 * @param {string[]} [props.locationIds] - One of location, locationId, locationIds or viewId will be provided
 * @param {string} [props.viewId] - One of location, locationId, locationIds or viewId will be provided
 * @param {string} props.startTime
 * @param {string} props.endTime
 * @param {({ name: string, data: object }) => void} props.onEvent
 * @param {boolean} props.isLocationIdCustom
 * @param {boolean} props.isLocationIdsCustom
 * @param {string} [props.mode]
 */
function App({
  location,
  locationId,
  locationIds,
  viewId,
  startTime,
  endTime,
  onEvent,
  isLocationIdCustom,
  isLocationIdsCustom,
  mode,
}) {
  return (
    <div className={styles.root}>
      <ColumnStack padding={30} align={STACK_ALIGN.CENTER}>
        <AppIcon className={styles.icon} />
        <h1>Weather Intelligence Platform AI Studio 💠</h1>
        <h2>✨ Let your imagination run wild ✨</h2>
      </ColumnStack>
    </div>
  );
}

export { App };
