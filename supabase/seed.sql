-- Fictional gyms and development data. No real partnerships.
insert into plans (code, name_en, name_ar, price_fils, visits, duration_days, auto_renew, freeze_allowed, active) values
  ('trip_pass', 'Trip Pass', 'باقة الرحلة', 17900, 5, 7, false, false, true),
  ('roam_8', 'Roam 8', 'روم 8', 29900, 8, 30, true, true, true),
  ('roam_16', 'Roam 16', 'روم 16', 54900, 16, 30, true, true, true),
  ('corporate', 'Corporate', 'الشركات', null, null, 365, false, false, false);

with emirates (code, city, city_ar, lat, lng, areas) as (values
  ('abu_dhabi', 'Abu Dhabi', 'أبوظبي', 24.4539, 54.3773, array['Al Danah','Khalifa City','Al Reem']),
  ('dubai', 'Dubai', 'دبي', 25.2048, 55.2708, array['Business Bay','Al Barsha','Deira']),
  ('sharjah', 'Sharjah', 'الشارقة', 25.3463, 55.4209, array['Al Majaz','Al Nahda','Muwaileh']),
  ('ajman', 'Ajman', 'عجمان', 25.4052, 55.5136, array['Al Rashidiya','Al Nuaimiya','Al Jurf']),
  ('umm_al_quwain', 'Umm Al Quwain', 'أم القيوين', 25.5647, 55.5552, array['Al Salamah','Al Ramlah','Old Town']),
  ('ras_al_khaimah', 'Ras Al Khaimah', 'رأس الخيمة', 25.7895, 55.9432, array['Al Nakheel','Al Hamra','Khuzam']),
  ('fujairah', 'Fujairah', 'الفجيرة', 25.1288, 56.3265, array['Al Faseel','Sakamkam','Merashid'])
),
kinds (n, name_en, name_ar, tier, visit_cost, payout_fils, women_only, amenities) as (values
  (1, 'Falcon Fitness', 'فالكون للياقة', 'standard', 1, 2200, false, array['weights','cardio','showers','parking']),
  (2, 'Dune Performance Club', 'نادي ديون للأداء', 'premium', 2, 5200, false, array['weights','cardio','showers','pool','sauna','classes']),
  (3, 'Pearl Women Studio', 'استوديو بيرل للسيدات', 'standard', 1, 2600, true, array['cardio','showers','classes','prayer_room'])
)
insert into gyms (name_en, name_ar, emirate, city, area, location, tier, visit_cost, payout_fils, women_only, amenities, status)
select k.name_en || ' ' || e.city, k.name_ar || ' ' || e.city_ar, e.code::emirate, e.city, e.areas[k.n],
  extensions.st_setsrid(extensions.st_makepoint(e.lng + (k.n - 2) * 0.012, e.lat + (k.n - 2) * 0.008), 4326)::extensions.geography,
  k.tier::gym_tier, k.visit_cost, k.payout_fils, k.women_only, k.amenities, 'active'
from emirates e cross join kinds k;

insert into gym_hours (gym_id, weekday, opens, closes)
select g.id, d, '06:00', '23:00' from gyms g cross join generate_series(1, 7) d;
