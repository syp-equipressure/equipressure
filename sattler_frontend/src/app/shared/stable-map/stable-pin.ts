import * as L from 'leaflet';

// Styles: _stable-pin.scss (global, because Leaflet adds the markers outside of the components)

/** Pin with a horse, the badge shows how many customers have horses in the stable. */
/** Without a count (null) the pin shows only the horse, e.g. in the small map of a customer profile. */
export function stableIcon(customerCount: number | null, isSelected: boolean): L.DivIcon {
  const size: [number, number] = isSelected ? [44, 54] : [36, 44];
  return L.divIcon({
    className: 'stable-pin-wrapper',
    html: `<span class="stable-pin${isSelected ? ' is-selected' : ''}">
             <span class="stable-pin-horse"></span>
             ${customerCount === null ? '' : `<span class="stable-pin-count">${customerCount}</span>`}
           </span>`,
    iconSize: size,
    iconAnchor: [size[0] / 2, size[1]],
  });
}
