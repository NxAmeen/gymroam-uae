insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('profile-photos', 'profile-photos', false, 5242880, array['image/jpeg','image/png']),
  ('gym-photos', 'gym-photos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy profile_photo_own on storage.objects for all to authenticated
  using (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy gym_photo_manage on storage.objects for all to authenticated
  using (bucket_id = 'gym-photos' and (public.is_admin()
         or (storage.foldername(name))[1] in (select m::text from public.manager_gym_ids() m)))
  with check (bucket_id = 'gym-photos' and (public.is_admin()
         or (storage.foldername(name))[1] in (select m::text from public.manager_gym_ids() m)));
