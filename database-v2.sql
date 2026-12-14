-- Version 2, safely repeatable; existing responses remain unchanged.
begin;
create table if not exists public.responses_v2 (
id uuid primary key, created_at timestamptz not null default now(),
age text not null check (age in ('Unter 18 Jahre','18–29 Jahre','30–44 Jahre','45–59 Jahre','60 Jahre oder älter')),
q1 text not null check (q1 in ('Sehr oft','Oft','Manchmal','Selten','Nie','Ich bin mir nicht sicher')),
q2 text not null check (q2 in ('Bei vertrauter Musik sind sie meist stärker.','Bei beiden sind sie ungefähr gleich stark.','Bei neuer Musik sind sie meist stärker.','Das ist von Stück zu Stück unterschiedlich.','Ich kann das nicht einschätzen.')),
q3 text not null check (q3 in ('Ja','Nein','Ich bin mir nicht sicher')),
q4 text not null check (q4 in ('Ja','Nein','Ich bin mir nicht sicher')),
q5 text not null check (q5 in ('Ja','Nein','Ich bin mir nicht sicher')),
q6 text  check (q6 in ('Sehr gut','Eher gut','Kaum','Ich kannte es noch nicht','Ich weiß es nicht mehr')),
q7 text  check (q7 in ('Es stand für mich im Mittelpunkt. Ich habe zum Beispiel bewusst zugehört, mitgesungen oder dazu getanzt.','Es lief für mich eher im Hintergrund. Ich war vor allem mit etwas anderem beschäftigt, zum Beispiel mit einem Gespräch.','Mal habe ich bewusst auf die Musik geachtet, mal lief sie für mich im Hintergrund.','Ich weiß nicht mehr, wie sehr ich damals auf die Musik geachtet habe.')),
q9 text  check (q9 in ('Ja, stark','Ja, etwas','Nein','Ich bin mir nicht sicher')),
q8 text[] check (q8 is null or (cardinality(q8) between 1 and 8 and array_position(q8,null) is null and q8 <@ array['Pop','Rock / Metal','Hip-Hop / Rap','Elektronische Musik','Klassische Musik','Schlager / Volksmusik','Jazz / Blues / Soul','Andere Musikrichtung','Ich weiß es nicht']::text[] and (not ('Ich weiß es nicht'=any(q8)) or cardinality(q8)=1))),
q10 text check (char_length(q10)<=1000), q11 text check (char_length(q11)<=1000),
constraint v2_branch check ((q5='Ja' and q6 is not null and q8 is not null and q9 is not null) or (q5<>'Ja' and q6 is null and q7 is null and q8 is null and q9 is null and q10 is null and q11 is null))
);
alter table public.responses_v2 enable row level security;
revoke all on public.responses_v2 from public,anon,authenticated;
grant insert (id,age,q1,q2,q3,q4,q5,q6,q7,q8,q9,q10,q11) on public.responses_v2 to anon;
grant select on public.responses_v2 to authenticated;
drop policy if exists survey_v2_submit on public.responses_v2;
create policy survey_v2_submit on public.responses_v2 for insert to anon with check (true);
drop policy if exists survey_v2_read on public.responses_v2;
create policy survey_v2_read on public.responses_v2 for select to authenticated using ((select public.is_reviewer()));

commit;

select (select count(*) from public.responses) as bisherige_antworten,
       (select count(*) from public.responses_v2) as neue_antworten,
       (select count(*) from private.survey_reviewers) as berechtigte_admins,
       (select relrowsecurity from pg_class where oid='public.responses_v2'::regclass) as zugriffsschutz_aktiv;
