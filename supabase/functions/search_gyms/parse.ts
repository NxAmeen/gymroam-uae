const EMIRATES = ['abu_dhabi', 'dubai', 'sharjah', 'ajman', 'umm_al_quwain', 'ras_al_khaimah', 'fujairah'];
const TIERS = ['standard', 'premium'];
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const text = (max: number) => (v: unknown) => typeof v === 'string' && v.length <= max;
const flag = (v: unknown) => typeof v === 'boolean';
const range = (min: number, max: number) => (v: unknown) =>
  typeof v === 'number' && v >= min && v <= max;
const list = (max: number, item: (v: unknown) => boolean) => (v: unknown) =>
  Array.isArray(v) && v.length <= max && v.every(item);

const FIELDS: Record<string, (v: unknown) => boolean> = {
  query: text(100),
  emirate: (v) => EMIRATES.includes(v as string),
  tier: (v) => TIERS.includes(v as string),
  amenities: list(20, text(40)),
  open_now: flag,
  women_only: flag,
  lat: range(-90, 90),
  lng: range(-180, 180),
  radius_m: range(1, 500_000),
  ids: list(500, (v) => typeof v === 'string' && UUID.test(v)),
  limit: range(1, 500),
};

/** Validates a request body and returns the arguments for the search_gyms SQL function. */
export function parseSearch(body: unknown): Record<string, unknown> {
  const invalid = () => new Error('INVALID_INPUT');
  if (typeof body !== 'object' || body === null || Array.isArray(body)) throw invalid();
  const input = body as Record<string, unknown>;
  if ((input.lat == null) !== (input.lng == null)) throw invalid();

  const args: Record<string, unknown> = {};
  for (const [name, valid] of Object.entries(FIELDS)) {
    const value = input[name];
    if (value == null) continue;
    if (!valid(value)) throw invalid();
    args[`p_${name}`] = value;
  }
  return args;
}
