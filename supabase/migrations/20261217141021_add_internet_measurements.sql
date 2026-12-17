create table if not exists public.medicoes_internet (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  visita_id uuid references public.visitas(id) on delete set null,
  tecnico text,
  medida_em timestamptz not null default now(),
  download_mbps numeric(10,2),
  upload_mbps numeric(10,2),
  latencia_ms numeric(10,2),
  jitter_ms numeric(10,2),
  tipo_conexao text,
  provedor text,
  observacoes text,
  origem text not null default 'manual',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint medicoes_internet_origem_check check (origem in ('automatico', 'manual')),
  constraint medicoes_internet_metricas_check check (
    download_mbps is not null or upload_mbps is not null or latencia_ms is not null
  ),
  constraint medicoes_internet_valores_check check (
    coalesce(download_mbps, 0) >= 0
    and coalesce(upload_mbps, 0) >= 0
    and coalesce(latencia_ms, 0) >= 0
    and coalesce(jitter_ms, 0) >= 0
  )
);

create index if not exists medicoes_internet_fazenda_data_idx
  on public.medicoes_internet(fazenda_id, medida_em desc);

create index if not exists medicoes_internet_visita_idx
  on public.medicoes_internet(visita_id)
  where visita_id is not null;

create index if not exists medicoes_internet_user_idx
  on public.medicoes_internet(user_id)
  where user_id is not null;

grant select, insert, update, delete on table public.medicoes_internet to authenticated;
grant select, insert, update, delete on table public.medicoes_internet to service_role;

alter table public.medicoes_internet enable row level security;

drop policy if exists "medicoes_internet_select_access" on public.medicoes_internet;
drop policy if exists "medicoes_internet_insert_admin" on public.medicoes_internet;
drop policy if exists "medicoes_internet_update_admin" on public.medicoes_internet;
drop policy if exists "medicoes_internet_delete_admin" on public.medicoes_internet;

create policy "medicoes_internet_select_access"
on public.medicoes_internet for select
to authenticated
using (public.can_view_fazenda(fazenda_id));

create policy "medicoes_internet_insert_admin"
on public.medicoes_internet for insert
to authenticated
with check (
  public.can_write_fazenda(fazenda_id)
  and ((select auth.uid()) = user_id)
);

create policy "medicoes_internet_update_admin"
on public.medicoes_internet for update
to authenticated
using (public.can_write_fazenda(fazenda_id))
with check (public.can_write_fazenda(fazenda_id));

create policy "medicoes_internet_delete_admin"
on public.medicoes_internet for delete
to authenticated
using (public.can_write_fazenda(fazenda_id));
