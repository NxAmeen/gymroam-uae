import { describe, expect, it } from 'vitest';
import { parseSearch } from '../functions/search_gyms/parse';

describe('parseSearch', () => {
  it('maps a request to database arguments', () => {
    expect(parseSearch({ query: 'deira', emirate: 'dubai', open_now: true, lat: 25.2, lng: 55.3, radius_m: 25000 }))
      .toEqual({ p_query: 'deira', p_emirate: 'dubai', p_open_now: true, p_lat: 25.2, p_lng: 55.3, p_radius_m: 25000 });
    expect(parseSearch({})).toEqual({});
  });

  it('rejects bad input', () => {
    for (const bad of [null, [], { emirate: 'muscat' }, { tier: 'gold' }, { query: 'x'.repeat(101) },
      { lat: 25 }, { lat: 91, lng: 0 }, { lat: '25', lng: '55' }, { open_now: 'yes' }, { amenities: [1] },
      { ids: ['nope'] }, { radius_m: -1 }, { limit: 10000 }]) {
      expect(() => parseSearch(bad), JSON.stringify(bad)).toThrow('INVALID_INPUT');
    }
  });
});
