-- Run once in a NEW dedicated Supabase project. No service-role key in the browser.
begin;
create schema if not exists private;
create table if not exists private.survey_reviewers (user_id uuid primary key references auth.users(id) on delete cascade);
revoke all on schema private from public, anon, authenticated;
revoke all on private.survey_reviewers from public, anon, authenticated;
alter table private.survey_reviewers enable row level security;
grant usage on schema private to authenticated;
grant select (user_id) on private.survey_reviewers to authenticated;
create policy reviewer_own_row on private.survey_reviewers for select to authenticated using (user_id = (select auth.uid()));
create or replace function public.is_reviewer() returns boolean language sql stable security invoker set search_path = '' as $$
 select exists (select 1 from private.survey_reviewers r where r.user_id = auth.uid());
$$;
revoke all on function public.is_reviewer() from public, anon, authenticated;
grant execute on function public.is_reviewer() to authenticated;
create table public.responses (
  id uuid primary key,
  created_at timestamptz not null default now(),
  age text not null check (age in ('unter 18', '18–29', '30–44', '45–59', '60 oder älter')),
  q1 text not null check (q1 in ('Ja', 'Nein', 'Ich bin mir nicht sicher')),
  q2 text not null check (q2 in ('Ja', 'Nein', 'Ich bin mir nicht sicher', 'Möchte ich nicht beantworten')),
  q3 text not null check (q3 in ('Ja', 'Nein', 'Ich bin mir nicht sicher')),
  q4 text check (q4 in ('Sehr gut', 'Eher gut', 'Kaum', 'Ich kannte es noch nicht', 'Ich weiß es nicht mehr')),
  q5 text check (q5 in ('Es war ein wichtiger Teil des Erlebnisses und stand im Mittelpunkt (der Situation).', 'Es lief eher im Hintergrund.', 'Es war zu hören, aber ich weiß nicht mehr, welche Rolle es spielte.', 'Es war damals nicht zu hören, aber ich verbinde es trotzdem mit dem Erlebnis.', 'Ich weiß nicht mehr, ob es damals zu hören war.')),
  q6 text check (q6 in ('Pop', 'Rock/Metal', 'Hip-Hop/Rap', 'Elektronische Musik', 'Klassische Musik', 'Schlager/Volksmusik', 'Jazz/Blues/Soul', 'Andere Musikrichtung', 'Ich weiß es nicht')),
  q7 text check (q7 in ('Ja, stark', 'Ja, etwas', 'Nein', 'Ich bin mir nicht sicher')),
  q8 text check (char_length(q8) <= 1000),
  q9 text check (char_length(q9) <= 1000),
  constraint branch_consistency check (
    (q3 = 'Ja' and q4 is not null and q5 is not null and q6 is not null and q7 is not null)
    or (q3 <> 'Ja' and q4 is null and q5 is null and q6 is null and q7 is null and q8 is null)
  )
);
alter table public.responses enable row level security;
revoke all on public.responses from public, anon, authenticated;
grant insert (id,age,q1,q2,q3,q4,q5,q6,q7,q8,q9) on public.responses to anon;
grant select on public.responses to authenticated;
create policy survey_public_submit on public.responses for insert to anon with check (false); -- closed until approval
create policy survey_reviewer_read on public.responses for select to authenticated using ((select public.is_reviewer()));
commit;
-- Create reviewer accounts in Authentication > Users (disable public signup).
-- Then for EACH reviewer run this statement with their actual email:
-- insert into private.survey_reviewers(user_id) select id from auth.users where email = 'AUSWERTUNG@example.com' on conflict do nothing;
-- To enable submissions after privacy approval: alter policy survey_public_submit on public.responses with check (true);
-- To stop submissions after the study: revoke insert (id,age,q1,q2,q3,q4,q5,q6,q7,q8,q9) on public.responses from anon;
-- To delete all responses after the agreed retention period, as project owner: truncate public.responses;
