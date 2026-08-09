create extension if not exists pgcrypto;
create table if not exists public.appointments(id uuid primary key default gen_random_uuid(),customer_name text not null,whatsapp text not null,email text,service text not null check(service in('masculino','feminino')),appointment_date date not null,appointment_time time not null,status text not null default 'confirmado' check(status in('confirmado','cancelado')),created_at timestamptz not null default now());
create unique index if not exists appointments_active_slot_unique on public.appointments(appointment_date,appointment_time) where status='confirmado';
alter table public.appointments enable row level security;
drop policy if exists "public_read_appointments" on public.appointments;
create policy "public_read_appointments" on public.appointments for select to anon,authenticated using(true);
drop policy if exists "public_insert_appointments" on public.appointments;
create policy "public_insert_appointments" on public.appointments for insert to anon,authenticated with check(
 length(trim(customer_name))>=2
 and length(regexp_replace(whatsapp,'\D','','g'))>=8
 and service in('masculino','feminino')
 and extract(dow from appointment_date) between 1 and 6
 and (
   (extract(dow from appointment_date)=1 and ((appointment_time between time '08:00' and time '12:00') or (appointment_time between time '15:40' and time '19:30')))
   or (extract(dow from appointment_date) in(2,3) and ((appointment_time between time '08:00' and time '12:00') or (appointment_time between time '15:40' and time '20:00')))
   or (extract(dow from appointment_date)=4 and ((appointment_time between time '07:30' and time '12:00') or (appointment_time between time '15:40' and time '20:00')))
   or (extract(dow from appointment_date)=5 and ((appointment_time between time '07:00' and time '12:00') or (appointment_time between time '15:40' and time '20:00')))
   or (extract(dow from appointment_date)=6 and ((appointment_time between time '07:30' and time '12:00') or (appointment_time between time '15:00' and time '19:00')))
 )
);

drop policy if exists "owner_update_appointments" on public.appointments;
create policy "owner_update_appointments" on public.appointments for update to authenticated using(auth.jwt()->>'email'='mengofla773@gmail.com') with check(auth.jwt()->>'email'='mengofla773@gmail.com');
drop policy if exists "owner_delete_appointments" on public.appointments;
create policy "owner_delete_appointments" on public.appointments for delete to authenticated using(auth.jwt()->>'email'='mengofla773@gmail.com');
