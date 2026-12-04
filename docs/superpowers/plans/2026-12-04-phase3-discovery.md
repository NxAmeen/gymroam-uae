# Phase 3 Discovery Implementation Plan

> Executed natively in session.

**Goal:** members find gyms (search, filters, list, map, detail, favourites); admins onboard gyms.

**Spec:** `../specs/2026-12-04-gymroam-phase1-plan.md`

## Global Constraints

- As Phase 2. Search under 2 s on 4G. Location asked only when the member taps "Near me"; everything works if denied.
- Gym payout is never readable by members or staff.
- No map key in the repository. Without one, the list works and the map says it is not set up.

## Review Focus

- Opening hours that cross midnight; Dubai time, not device time.
- `%`, `_` and Arabic text in the search box.
- Location denied: list still loads, with a message.
- No results near the member: offer a wider radius.
- A gym pending approval never appears to members.

## Tasks

1. **Database** (`0004_discovery.sql`, `tests/search.test.ts`): hide `payout_fils`; `gym_is_open(uuid, timestamptz)`;
   `search_gyms(...)`; `admin_list_gyms()`, `admin_save_gym(jsonb)`, `admin_set_gym_hours(uuid, jsonb)`.
2. **Edge Function** `search_gyms`: `parseSearch(body)` validates input, then calls the RPC as the caller.
3. **Models and data:** `Gym`, `GymDetail`, `GymFilter`, `GymRepository`, `AdminGymRepository` and Supabase implementations.
4. **Member app:** explore list with search and filters, near me, map toggle, detail with directions, favourite, Trips shows saved.
5. **Portal:** gym list, add and edit, hours, approve and suspend, photo upload.
