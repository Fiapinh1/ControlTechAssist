create extension if not exists pgcrypto;

create table if not exists public.fazendas (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  nome text not null,
  central text,
  regional_nome text,
  veterinario_apoio text,
  responsavel text,
  telefone text,
  estado_uf text,
  estado_nome text,
  cidade text,
  codigo_ibge_cidade text,
  latitude numeric,
  longitude numeric,
  localizacao_origem text,
  endereco text,
  qtd_colares_prevista integer default 0,
  qtd_colares_instalada integer default 0,
  qtd_colares_entregue_cliente integer default 0,
  motivo_colares_restantes text,
  observacoes_colares text,
  servico_inicio_em timestamptz,
  servico_fim_em timestamptz,
  servico_responsavel text,
  servico_observacoes text,
  status text default 'Não iniciada',
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.equipamentos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  fazenda_id uuid references public.fazendas(id) on delete cascade,
  tipo text,
  codigo_original text,
  apelido text,
  local_nome text,
  latitude numeric,
  longitude numeric,
  status text default 'Planejado',
  instalado_em date,
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.visitas (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  fazenda_id uuid references public.fazendas(id) on delete cascade,
  tipo text,
  data_visita date default current_date,
  resumo text,
  problemas text,
  solucao text,
  pendencias text,
  proxima_acao text,
  status text,
  iniciada_em timestamptz,
  finalizada_em timestamptz,
  responsavel_tecnico text,
  parent_visit_id uuid references public.visitas(id) on delete set null,
  resolved_by_visit_id uuid references public.visitas(id) on delete set null,
  resolved_at timestamptz,
  retorno_necessario boolean not null default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.checklists_fazenda (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  fazenda_id uuid references public.fazendas(id) on delete cascade,
  tipo text,
  titulo text,
  itens_json jsonb default '[]'::jsonb,
  status text,
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.diagnosticos_realizados (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  fazenda_id uuid references public.fazendas(id) on delete set null,
  equipamento_id uuid references public.equipamentos(id) on delete set null,
  categoria text,
  sintoma text,
  resultado text,
  acoes_realizadas text,
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.fazendas enable row level security;
alter table public.equipamentos enable row level security;
alter table public.visitas enable row level security;
alter table public.checklists_fazenda enable row level security;
alter table public.diagnosticos_realizados enable row level security;

drop policy if exists "fazendas_select_own" on public.fazendas;
drop policy if exists "fazendas_insert_own" on public.fazendas;
drop policy if exists "fazendas_update_own" on public.fazendas;
drop policy if exists "fazendas_delete_own" on public.fazendas;
create policy "fazendas_select_own" on public.fazendas for select using (auth.uid() = user_id);
create policy "fazendas_insert_own" on public.fazendas for insert with check (auth.uid() = user_id);
create policy "fazendas_update_own" on public.fazendas for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "fazendas_delete_own" on public.fazendas for delete using (auth.uid() = user_id);

drop policy if exists "equipamentos_select_own" on public.equipamentos;
drop policy if exists "equipamentos_insert_own" on public.equipamentos;
drop policy if exists "equipamentos_update_own" on public.equipamentos;
drop policy if exists "equipamentos_delete_own" on public.equipamentos;
create policy "equipamentos_select_own" on public.equipamentos for select using (auth.uid() = user_id);
create policy "equipamentos_insert_own" on public.equipamentos for insert with check (auth.uid() = user_id);
create policy "equipamentos_update_own" on public.equipamentos for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "equipamentos_delete_own" on public.equipamentos for delete using (auth.uid() = user_id);

drop policy if exists "visitas_select_own" on public.visitas;
drop policy if exists "visitas_insert_own" on public.visitas;
drop policy if exists "visitas_update_own" on public.visitas;
drop policy if exists "visitas_delete_own" on public.visitas;
create policy "visitas_select_own" on public.visitas for select using (auth.uid() = user_id);
create policy "visitas_insert_own" on public.visitas for insert with check (auth.uid() = user_id);
create policy "visitas_update_own" on public.visitas for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "visitas_delete_own" on public.visitas for delete using (auth.uid() = user_id);

drop policy if exists "checklists_select_own" on public.checklists_fazenda;
drop policy if exists "checklists_insert_own" on public.checklists_fazenda;
drop policy if exists "checklists_update_own" on public.checklists_fazenda;
drop policy if exists "checklists_delete_own" on public.checklists_fazenda;
create policy "checklists_select_own" on public.checklists_fazenda for select using (auth.uid() = user_id);
create policy "checklists_insert_own" on public.checklists_fazenda for insert with check (auth.uid() = user_id);
create policy "checklists_update_own" on public.checklists_fazenda for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "checklists_delete_own" on public.checklists_fazenda for delete using (auth.uid() = user_id);

drop policy if exists "diagnosticos_select_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_insert_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_update_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_delete_own" on public.diagnosticos_realizados;
create policy "diagnosticos_select_own" on public.diagnosticos_realizados for select using (auth.uid() = user_id);
create policy "diagnosticos_insert_own" on public.diagnosticos_realizados for insert with check (auth.uid() = user_id);
create policy "diagnosticos_update_own" on public.diagnosticos_realizados for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "diagnosticos_delete_own" on public.diagnosticos_realizados for delete using (auth.uid() = user_id);


-- Atualização V1.5.3: separar fazendas por central, regional e apoio veterinário.
alter table public.fazendas
add column if not exists central text,
add column if not exists regional_nome text,
add column if not exists veterinario_apoio text;


alter table public.fazendas
add column if not exists estado_uf text,
add column if not exists estado_nome text,
add column if not exists codigo_ibge_cidade text,
add column if not exists latitude numeric,
add column if not exists longitude numeric,
add column if not exists localizacao_origem text;


-- V2.0: planejamento de cobertura de antenas
create table if not exists public.planejamentos_antena (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  nome text not null,
  tipo_antena text default 'VP4102',
  latitude numeric not null,
  longitude numeric not null,
  raio_metros integer not null default 200,
  status text default 'Planejado',
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.planejamentos_antena enable row level security;
drop policy if exists "planejamentos_select_own" on public.planejamentos_antena;
create policy "planejamentos_select_own" on public.planejamentos_antena for select using (auth.uid() = user_id);
drop policy if exists "planejamentos_insert_own" on public.planejamentos_antena;
create policy "planejamentos_insert_own" on public.planejamentos_antena for insert with check (auth.uid() = user_id);
drop policy if exists "planejamentos_update_own" on public.planejamentos_antena;
create policy "planejamentos_update_own" on public.planejamentos_antena for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "planejamentos_delete_own" on public.planejamentos_antena;
create policy "planejamentos_delete_own" on public.planejamentos_antena for delete using (auth.uid() = user_id);

-- V2.1: planejamento de obstáculos e validação real de cobertura
create table if not exists public.obstaculos_cobertura (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  planejamento_id uuid references public.planejamentos_antena(id) on delete set null,
  nome text,
  tipo text not null,
  geometria text not null default 'ponto',
  pontos_json jsonb not null default '[]'::jsonb,
  altura_m numeric,
  intensidade text default 'Média',
  observacoes text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.testes_cobertura (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  planejamento_id uuid references public.planejamentos_antena(id) on delete set null,
  resultado text not null,
  latitude numeric not null,
  longitude numeric not null,
  observacoes text,
  testado_em timestamptz default now(),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.obstaculos_cobertura enable row level security;
alter table public.testes_cobertura enable row level security;

drop policy if exists "obstaculos_owner_all" on public.obstaculos_cobertura;
create policy "obstaculos_owner_all" on public.obstaculos_cobertura for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "testes_owner_all" on public.testes_cobertura;
create policy "testes_owner_all" on public.testes_cobertura for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- V2.2: raio estimado salvo diretamente no equipamento VP4102
alter table public.equipamentos
add column if not exists raio_metros integer default 75;

-- V3.3: compartilhamento de fazendas por usuario
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique,
  nome text,
  empresa_acesso text default 'Urus',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.profiles
add column if not exists empresa_acesso text default 'Urus';

update public.profiles
set empresa_acesso = 'Urus'
where empresa_acesso is null
   or empresa_acesso = ''
   or empresa_acesso not in ('Alta Genetics', 'Genex Brasil', 'Urus');

alter table public.profiles
alter column empresa_acesso set default 'Urus',
alter column empresa_acesso set not null;

do $$
begin
  alter table public.profiles
    add constraint profiles_empresa_acesso_check
    check (empresa_acesso in ('Alta Genetics', 'Genex Brasil', 'Urus'));
exception
  when duplicate_object then null;
end $$;

create table if not exists public.fazenda_membros (
  id uuid primary key default gen_random_uuid(),
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('viewer','admin')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique (fazenda_id, user_id)
);

do $$
begin
  alter table public.fazenda_membros
    add constraint fazenda_membros_user_profile_fk
    foreign key (user_id) references public.profiles(id) on delete cascade;
exception
  when duplicate_object then null;
end $$;

alter table public.profiles enable row level security;
alter table public.fazenda_membros enable row level security;

create or replace function public.farm_role(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns text
language sql
stable
security definer
set search_path = public
as $$
  select case
    when target_user_id is null then null
    when exists (
      select 1 from public.fazendas f
      where f.id = target_fazenda_id and f.user_id = target_user_id
    ) then 'owner'
    else (
      select m.role from public.fazenda_membros m
      where m.fazenda_id = target_fazenda_id and m.user_id = target_user_id
      limit 1
    )
  end
$$;

create or replace function public.can_view_fazenda(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.farm_role(target_fazenda_id, target_user_id) is not null
$$;

create or replace function public.can_write_fazenda(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.farm_role(target_fazenda_id, target_user_id) in ('owner','admin')
$$;

create or replace function public.is_fazenda_owner(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.farm_role(target_fazenda_id, target_user_id) = 'owner'
$$;

create or replace function public.user_empresa_acesso(target_user_id uuid default auth.uid())
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (
      select p.empresa_acesso
      from public.profiles p
      where p.id = target_user_id
      limit 1
    ),
    'Sem acesso'
  )
$$;

create or replace function public.can_access_central(target_central text, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select case
    when target_user_id is null then false
    when public.user_empresa_acesso(target_user_id) = 'Urus' then true
    else coalesce(nullif(target_central, ''), 'Outra / Não informado') = public.user_empresa_acesso(target_user_id)
  end
$$;

create or replace function public.can_view_fazenda(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.farm_role(target_fazenda_id, target_user_id) is not null
$$;

create or replace function public.can_write_fazenda(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.fazendas f
    where f.id = target_fazenda_id
      and public.farm_role(target_fazenda_id, target_user_id) in ('owner','admin')
      and public.can_access_central(f.central, target_user_id)
  )
$$;

grant execute on function public.farm_role(uuid, uuid) to authenticated;

-- As funcoes de autorizacao sao internas ao app autenticado.
revoke all on function public.farm_role(uuid, uuid) from public, anon;
revoke all on function public.can_view_fazenda(uuid, uuid) from public, anon;
revoke all on function public.can_write_fazenda(uuid, uuid) from public, anon;
revoke all on function public.is_fazenda_owner(uuid, uuid) from public, anon;
revoke all on function public.user_empresa_acesso(uuid) from public, anon;
revoke all on function public.user_app_role(uuid) from public, anon;
revoke all on function public.user_profile_active(uuid) from public, anon;
revoke all on function public.is_app_admin(uuid) from public, anon;
revoke all on function public.can_access_central(text, uuid) from public, anon;
revoke all on function public.promote_first_admin() from public, anon;
revoke all on function public.save_fazenda(jsonb) from public, anon;

grant execute on function public.farm_role(uuid, uuid) to authenticated;
grant execute on function public.can_view_fazenda(uuid, uuid) to authenticated;
grant execute on function public.can_write_fazenda(uuid, uuid) to authenticated;
grant execute on function public.is_fazenda_owner(uuid, uuid) to authenticated;
grant execute on function public.user_empresa_acesso(uuid) to authenticated;
grant execute on function public.user_app_role(uuid) to authenticated;
grant execute on function public.user_profile_active(uuid) to authenticated;
grant execute on function public.is_app_admin(uuid) to authenticated;
grant execute on function public.can_access_central(text, uuid) to authenticated;
grant execute on function public.promote_first_admin() to authenticated;
grant execute on function public.save_fazenda(jsonb) to authenticated;

alter function public.set_updated_at() set search_path = public;

create index if not exists grupos_acesso_created_by_idx on public.grupos_acesso(created_by);
create index if not exists grupo_usuarios_created_by_idx on public.grupo_usuarios(created_by);
create index if not exists fazenda_grupos_created_by_idx on public.fazenda_grupos(created_by);
grant execute on function public.can_view_fazenda(uuid, uuid) to authenticated;
grant execute on function public.can_write_fazenda(uuid, uuid) to authenticated;
grant execute on function public.is_fazenda_owner(uuid, uuid) to authenticated;
grant execute on function public.user_empresa_acesso(uuid) to authenticated;
grant execute on function public.can_access_central(text, uuid) to authenticated;

drop policy if exists "profiles_select_authenticated" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_select_authenticated" on public.profiles for select using (auth.uid() is not null);
create policy "profiles_insert_own" on public.profiles for insert with check (auth.uid() = id);
create policy "profiles_update_own" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "fazenda_membros_select_access" on public.fazenda_membros;
drop policy if exists "fazenda_membros_insert_owner" on public.fazenda_membros;
drop policy if exists "fazenda_membros_update_owner" on public.fazenda_membros;
drop policy if exists "fazenda_membros_delete_owner" on public.fazenda_membros;
create policy "fazenda_membros_select_access" on public.fazenda_membros for select using (public.can_view_fazenda(fazenda_id));
create policy "fazenda_membros_insert_owner" on public.fazenda_membros for insert with check (public.is_fazenda_owner(fazenda_id) and created_by = auth.uid());
create policy "fazenda_membros_update_owner" on public.fazenda_membros for update using (public.is_fazenda_owner(fazenda_id)) with check (public.is_fazenda_owner(fazenda_id));
create policy "fazenda_membros_delete_owner" on public.fazenda_membros for delete using (public.is_fazenda_owner(fazenda_id));

drop policy if exists "fazendas_select_own" on public.fazendas;
drop policy if exists "fazendas_insert_own" on public.fazendas;
drop policy if exists "fazendas_update_own" on public.fazendas;
drop policy if exists "fazendas_delete_own" on public.fazendas;
drop policy if exists "fazendas_select_access" on public.fazendas;
drop policy if exists "fazendas_insert_owner" on public.fazendas;
drop policy if exists "fazendas_update_admin" on public.fazendas;
drop policy if exists "fazendas_delete_owner" on public.fazendas;
drop policy if exists "fazendas_delete_admin" on public.fazendas;
create policy "fazendas_select_access" on public.fazendas for select using (public.can_view_fazenda(id));
create policy "fazendas_insert_owner" on public.fazendas for insert with check (auth.uid() = user_id and public.can_access_central(central));
create policy "fazendas_update_admin" on public.fazendas for update using (public.can_write_fazenda(id)) with check (public.can_write_fazenda(id) and public.can_access_central(central));
create policy "fazendas_delete_admin" on public.fazendas for delete using ((public.can_write_fazenda(id) or public.is_app_admin()) and public.can_access_central(central));

drop policy if exists "equipamentos_select_own" on public.equipamentos;
drop policy if exists "equipamentos_insert_own" on public.equipamentos;
drop policy if exists "equipamentos_update_own" on public.equipamentos;
drop policy if exists "equipamentos_delete_own" on public.equipamentos;
drop policy if exists "equipamentos_select_access" on public.equipamentos;
drop policy if exists "equipamentos_insert_admin" on public.equipamentos;
drop policy if exists "equipamentos_update_admin" on public.equipamentos;
drop policy if exists "equipamentos_delete_admin" on public.equipamentos;
create policy "equipamentos_select_access" on public.equipamentos for select using (public.can_view_fazenda(fazenda_id));
create policy "equipamentos_insert_admin" on public.equipamentos for insert with check (public.can_write_fazenda(fazenda_id));
create policy "equipamentos_update_admin" on public.equipamentos for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "equipamentos_delete_admin" on public.equipamentos for delete using (public.can_write_fazenda(fazenda_id));

drop policy if exists "visitas_select_own" on public.visitas;
drop policy if exists "visitas_insert_own" on public.visitas;
drop policy if exists "visitas_update_own" on public.visitas;
drop policy if exists "visitas_delete_own" on public.visitas;
drop policy if exists "visitas_select_access" on public.visitas;
drop policy if exists "visitas_insert_admin" on public.visitas;
drop policy if exists "visitas_update_admin" on public.visitas;
drop policy if exists "visitas_delete_admin" on public.visitas;
create policy "visitas_select_access" on public.visitas for select using (public.can_view_fazenda(fazenda_id));
create policy "visitas_insert_admin" on public.visitas for insert with check (public.can_write_fazenda(fazenda_id));
create policy "visitas_update_admin" on public.visitas for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "visitas_delete_admin" on public.visitas for delete using (public.can_write_fazenda(fazenda_id));

drop policy if exists "checklists_select_own" on public.checklists_fazenda;
drop policy if exists "checklists_insert_own" on public.checklists_fazenda;
drop policy if exists "checklists_update_own" on public.checklists_fazenda;
drop policy if exists "checklists_delete_own" on public.checklists_fazenda;
drop policy if exists "checklists_select_access" on public.checklists_fazenda;
drop policy if exists "checklists_insert_admin" on public.checklists_fazenda;
drop policy if exists "checklists_update_admin" on public.checklists_fazenda;
drop policy if exists "checklists_delete_admin" on public.checklists_fazenda;
create policy "checklists_select_access" on public.checklists_fazenda for select using (public.can_view_fazenda(fazenda_id));
create policy "checklists_insert_admin" on public.checklists_fazenda for insert with check (public.can_write_fazenda(fazenda_id));
create policy "checklists_update_admin" on public.checklists_fazenda for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "checklists_delete_admin" on public.checklists_fazenda for delete using (public.can_write_fazenda(fazenda_id));

-- Registros opcionais da qualidade da internet observada em cada visita.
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
  constraint medicoes_internet_metricas_check check (download_mbps is not null or upload_mbps is not null or latencia_ms is not null),
  constraint medicoes_internet_valores_check check (coalesce(download_mbps, 0) >= 0 and coalesce(upload_mbps, 0) >= 0 and coalesce(latencia_ms, 0) >= 0 and coalesce(jitter_ms, 0) >= 0)
);

create index if not exists medicoes_internet_fazenda_data_idx on public.medicoes_internet(fazenda_id, medida_em desc);
create index if not exists medicoes_internet_visita_idx on public.medicoes_internet(visita_id) where visita_id is not null;
create index if not exists medicoes_internet_user_idx on public.medicoes_internet(user_id) where user_id is not null;
grant select, insert, update, delete on table public.medicoes_internet to authenticated;
grant select, insert, update, delete on table public.medicoes_internet to service_role;
alter table public.medicoes_internet enable row level security;
drop policy if exists "medicoes_internet_select_access" on public.medicoes_internet;
drop policy if exists "medicoes_internet_insert_admin" on public.medicoes_internet;
drop policy if exists "medicoes_internet_update_admin" on public.medicoes_internet;
drop policy if exists "medicoes_internet_delete_admin" on public.medicoes_internet;
create policy "medicoes_internet_select_access" on public.medicoes_internet for select to authenticated using (public.can_view_fazenda(fazenda_id));
create policy "medicoes_internet_insert_admin" on public.medicoes_internet for insert to authenticated with check (public.can_write_fazenda(fazenda_id) and ((select auth.uid()) = user_id));
create policy "medicoes_internet_update_admin" on public.medicoes_internet for update to authenticated using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "medicoes_internet_delete_admin" on public.medicoes_internet for delete to authenticated using (public.can_write_fazenda(fazenda_id));

drop policy if exists "diagnosticos_select_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_insert_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_update_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_delete_own" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_select_access" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_insert_admin" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_update_admin" on public.diagnosticos_realizados;
drop policy if exists "diagnosticos_delete_admin" on public.diagnosticos_realizados;
create policy "diagnosticos_select_access" on public.diagnosticos_realizados for select using ((fazenda_id is null and auth.uid() = user_id) or public.can_view_fazenda(fazenda_id));
create policy "diagnosticos_insert_admin" on public.diagnosticos_realizados for insert with check ((fazenda_id is null and auth.uid() = user_id) or public.can_write_fazenda(fazenda_id));
create policy "diagnosticos_update_admin" on public.diagnosticos_realizados for update using ((fazenda_id is null and auth.uid() = user_id) or public.can_write_fazenda(fazenda_id)) with check ((fazenda_id is null and auth.uid() = user_id) or public.can_write_fazenda(fazenda_id));
create policy "diagnosticos_delete_admin" on public.diagnosticos_realizados for delete using ((fazenda_id is null and auth.uid() = user_id) or public.can_write_fazenda(fazenda_id));

drop policy if exists "planejamentos_select_own" on public.planejamentos_antena;
drop policy if exists "planejamentos_insert_own" on public.planejamentos_antena;
drop policy if exists "planejamentos_update_own" on public.planejamentos_antena;
drop policy if exists "planejamentos_delete_own" on public.planejamentos_antena;
drop policy if exists "planejamentos_select_access" on public.planejamentos_antena;
drop policy if exists "planejamentos_insert_admin" on public.planejamentos_antena;
drop policy if exists "planejamentos_update_admin" on public.planejamentos_antena;
drop policy if exists "planejamentos_delete_admin" on public.planejamentos_antena;
create policy "planejamentos_select_access" on public.planejamentos_antena for select using (public.can_view_fazenda(fazenda_id));
create policy "planejamentos_insert_admin" on public.planejamentos_antena for insert with check (public.can_write_fazenda(fazenda_id));
create policy "planejamentos_update_admin" on public.planejamentos_antena for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "planejamentos_delete_admin" on public.planejamentos_antena for delete using (public.can_write_fazenda(fazenda_id));

drop policy if exists "obstaculos_owner_all" on public.obstaculos_cobertura;
drop policy if exists "testes_owner_all" on public.testes_cobertura;
drop policy if exists "obstaculos_select_access" on public.obstaculos_cobertura;
drop policy if exists "obstaculos_insert_admin" on public.obstaculos_cobertura;
drop policy if exists "obstaculos_update_admin" on public.obstaculos_cobertura;
drop policy if exists "obstaculos_delete_admin" on public.obstaculos_cobertura;
drop policy if exists "testes_select_access" on public.testes_cobertura;
drop policy if exists "testes_insert_admin" on public.testes_cobertura;
drop policy if exists "testes_update_admin" on public.testes_cobertura;
drop policy if exists "testes_delete_admin" on public.testes_cobertura;
create policy "obstaculos_select_access" on public.obstaculos_cobertura for select using (public.can_view_fazenda(fazenda_id));
create policy "obstaculos_insert_admin" on public.obstaculos_cobertura for insert with check (public.can_write_fazenda(fazenda_id));
create policy "obstaculos_update_admin" on public.obstaculos_cobertura for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "obstaculos_delete_admin" on public.obstaculos_cobertura for delete using (public.can_write_fazenda(fazenda_id));
create policy "testes_select_access" on public.testes_cobertura for select using (public.can_view_fazenda(fazenda_id));
create policy "testes_insert_admin" on public.testes_cobertura for insert with check (public.can_write_fazenda(fazenda_id));
create policy "testes_update_admin" on public.testes_cobertura for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "testes_delete_admin" on public.testes_cobertura for delete using (public.can_write_fazenda(fazenda_id));

-- V3.6: produtividade por fazenda
alter table public.fazendas
add column if not exists servico_inicio_em timestamptz,
add column if not exists servico_fim_em timestamptz,
add column if not exists servico_responsavel text,
add column if not exists servico_observacoes text;

create index if not exists fazendas_servico_inicio_idx on public.fazendas(servico_inicio_em);
create index if not exists fazendas_servico_fim_idx on public.fazendas(servico_fim_em);

-- V3.8: evidencias fotograficas da instalacao
create table if not exists public.evidencias_fazenda (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  equipamento_id uuid references public.equipamentos(id) on delete set null,
  visita_id uuid references public.visitas(id) on delete set null,
  categoria text not null default 'Instalação finalizada',
  descricao text,
  arquivo_path text,
  arquivo_url text,
  arquivo_nome text,
  mime_type text,
  tamanho_bytes integer,
  inclui_relatorio boolean not null default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.evidencias_fazenda enable row level security;

drop policy if exists "evidencias_select_access" on public.evidencias_fazenda;
drop policy if exists "evidencias_insert_admin" on public.evidencias_fazenda;
drop policy if exists "evidencias_update_admin" on public.evidencias_fazenda;
drop policy if exists "evidencias_delete_admin" on public.evidencias_fazenda;
create policy "evidencias_select_access" on public.evidencias_fazenda for select using (public.can_view_fazenda(fazenda_id));
create policy "evidencias_insert_admin" on public.evidencias_fazenda for insert with check (public.can_write_fazenda(fazenda_id));
create policy "evidencias_update_admin" on public.evidencias_fazenda for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "evidencias_delete_admin" on public.evidencias_fazenda for delete using (public.can_write_fazenda(fazenda_id));

create index if not exists evidencias_fazenda_idx on public.evidencias_fazenda(fazenda_id, created_at desc);
create index if not exists evidencias_equipamento_idx on public.evidencias_fazenda(equipamento_id);
create index if not exists evidencias_visita_idx on public.evidencias_fazenda(visita_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'fazenda-evidencias',
  'fazenda-evidencias',
  false,
  10485760,
  array['image/jpeg','image/png','image/webp','image/heic','image/heif']::text[]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "evidencias_storage_select_access" on storage.objects;
drop policy if exists "evidencias_storage_insert_admin" on storage.objects;
drop policy if exists "evidencias_storage_update_admin" on storage.objects;
drop policy if exists "evidencias_storage_delete_admin" on storage.objects;
create policy "evidencias_storage_select_access" on storage.objects for select using (
  bucket_id = 'fazenda-evidencias'
  and public.can_view_fazenda((storage.foldername(name))[1]::uuid)
);
create policy "evidencias_storage_insert_admin" on storage.objects for insert with check (
  bucket_id = 'fazenda-evidencias'
  and public.can_write_fazenda((storage.foldername(name))[1]::uuid)
);
create policy "evidencias_storage_update_admin" on storage.objects for update using (
  bucket_id = 'fazenda-evidencias'
  and public.can_write_fazenda((storage.foldername(name))[1]::uuid)
) with check (
  bucket_id = 'fazenda-evidencias'
  and public.can_write_fazenda((storage.foldername(name))[1]::uuid)
);
create policy "evidencias_storage_delete_admin" on storage.objects for delete using (
  bucket_id = 'fazenda-evidencias'
  and public.can_write_fazenda((storage.foldername(name))[1]::uuid)
);

-- V3.19: controle de colares atendidos sem pendencia falsa
alter table public.fazendas
add column if not exists qtd_colares_entregue_cliente integer default 0,
add column if not exists motivo_colares_restantes text,
add column if not exists observacoes_colares text;

-- V3.10: salvamento seguro de fazenda pelo banco
create or replace function public.save_fazenda(payload jsonb)
returns public.fazendas
language plpgsql
security definer
set search_path = public
as $$
declare
  current_uid uuid := auth.uid();
  target_id uuid := coalesce(nullif(payload->>'id', '')::uuid, gen_random_uuid());
  target_central text;
  existing public.fazendas;
  result public.fazendas;
begin
  if current_uid is null then
    raise exception 'Usuario nao autenticado.';
  end if;

  select * into existing
  from public.fazendas
  where id = target_id;

  if not found then
    target_central := nullif(payload->>'central', '');

    if not public.can_access_central(target_central, current_uid) then
      raise exception 'Sem permissao para salvar fazenda desta central.';
    end if;

    insert into public.fazendas (
      id,
      user_id,
      nome,
      central,
      regional_nome,
      veterinario_apoio,
      responsavel,
      telefone,
      estado_uf,
      estado_nome,
      cidade,
      codigo_ibge_cidade,
      latitude,
      longitude,
      localizacao_origem,
      endereco,
      qtd_colares_prevista,
      qtd_colares_instalada,
      qtd_colares_entregue_cliente,
      motivo_colares_restantes,
      observacoes_colares,
      servico_inicio_em,
      servico_fim_em,
      servico_responsavel,
      servico_observacoes,
      status,
      observacoes,
      created_at,
      updated_at
    )
    values (
      target_id,
      current_uid,
      coalesce(nullif(payload->>'nome', ''), 'Nova fazenda'),
      target_central,
      nullif(payload->>'regional_nome', ''),
      nullif(payload->>'veterinario_apoio', ''),
      nullif(payload->>'responsavel', ''),
      nullif(payload->>'telefone', ''),
      nullif(payload->>'estado_uf', ''),
      nullif(payload->>'estado_nome', ''),
      nullif(payload->>'cidade', ''),
      nullif(payload->>'codigo_ibge_cidade', ''),
      nullif(payload->>'latitude', '')::numeric,
      nullif(payload->>'longitude', '')::numeric,
      nullif(payload->>'localizacao_origem', ''),
      nullif(payload->>'endereco', ''),
      coalesce(nullif(payload->>'qtd_colares_prevista', '')::integer, 0),
      coalesce(nullif(payload->>'qtd_colares_instalada', '')::integer, 0),
      coalesce(nullif(payload->>'qtd_colares_entregue_cliente', '')::integer, 0),
      nullif(payload->>'motivo_colares_restantes', ''),
      nullif(payload->>'observacoes_colares', ''),
      nullif(payload->>'servico_inicio_em', '')::timestamptz,
      nullif(payload->>'servico_fim_em', '')::timestamptz,
      nullif(payload->>'servico_responsavel', ''),
      nullif(payload->>'servico_observacoes', ''),
      coalesce(nullif(payload->>'status', ''), 'Não iniciada'),
      nullif(payload->>'observacoes', ''),
      coalesce(nullif(payload->>'created_at', '')::timestamptz, now()),
      now()
    )
    returning * into result;
  else
    target_central := coalesce(nullif(payload->>'central', ''), existing.central);

    if existing.user_id is not null and not public.can_write_fazenda(target_id, current_uid) then
      raise exception 'Sem permissao para alterar esta fazenda.';
    end if;

    if not public.can_access_central(target_central, current_uid) then
      raise exception 'Sem permissao para salvar fazenda desta central.';
    end if;

    update public.fazendas
    set
      user_id = coalesce(existing.user_id, current_uid),
      nome = coalesce(nullif(payload->>'nome', ''), existing.nome),
      central = target_central,
      regional_nome = nullif(payload->>'regional_nome', ''),
      veterinario_apoio = nullif(payload->>'veterinario_apoio', ''),
      responsavel = nullif(payload->>'responsavel', ''),
      telefone = nullif(payload->>'telefone', ''),
      estado_uf = nullif(payload->>'estado_uf', ''),
      estado_nome = nullif(payload->>'estado_nome', ''),
      cidade = nullif(payload->>'cidade', ''),
      codigo_ibge_cidade = nullif(payload->>'codigo_ibge_cidade', ''),
      latitude = nullif(payload->>'latitude', '')::numeric,
      longitude = nullif(payload->>'longitude', '')::numeric,
      localizacao_origem = nullif(payload->>'localizacao_origem', ''),
      endereco = nullif(payload->>'endereco', ''),
      qtd_colares_prevista = coalesce(nullif(payload->>'qtd_colares_prevista', '')::integer, 0),
      qtd_colares_instalada = coalesce(nullif(payload->>'qtd_colares_instalada', '')::integer, 0),
      qtd_colares_entregue_cliente = coalesce(nullif(payload->>'qtd_colares_entregue_cliente', '')::integer, 0),
      motivo_colares_restantes = nullif(payload->>'motivo_colares_restantes', ''),
      observacoes_colares = nullif(payload->>'observacoes_colares', ''),
      servico_inicio_em = nullif(payload->>'servico_inicio_em', '')::timestamptz,
      servico_fim_em = nullif(payload->>'servico_fim_em', '')::timestamptz,
      servico_responsavel = nullif(payload->>'servico_responsavel', ''),
      servico_observacoes = nullif(payload->>'servico_observacoes', ''),
      status = coalesce(nullif(payload->>'status', ''), existing.status),
      observacoes = nullif(payload->>'observacoes', ''),
      updated_at = now()
    where id = target_id
    returning * into result;
  end if;

  return result;
end;
$$;

grant execute on function public.save_fazenda(jsonb) to authenticated;

-- V3.17: ciclo de visitas de campo
alter table public.visitas
add column if not exists status text,
add column if not exists iniciada_em timestamptz,
add column if not exists finalizada_em timestamptz,
add column if not exists responsavel_tecnico text;

create index if not exists visitas_fazenda_status_idx on public.visitas(fazenda_id, status);
create index if not exists visitas_iniciada_idx on public.visitas(iniciada_em);

-- V3.10: retorno de visitas e resolução de pendências sem perder histórico
alter table public.visitas
add column if not exists parent_visit_id uuid references public.visitas(id) on delete set null,
add column if not exists resolved_by_visit_id uuid references public.visitas(id) on delete set null,
add column if not exists resolved_at timestamptz,
add column if not exists retorno_necessario boolean not null default false;

create index if not exists visitas_parent_visit_idx on public.visitas(parent_visit_id);
create index if not exists visitas_resolved_by_visit_idx on public.visitas(resolved_by_visit_id);
create index if not exists visitas_retorno_necessario_idx on public.visitas(fazenda_id, retorno_necessario);

-- V3.20: dados restritos por fazenda, visiveis apenas para owner/admin
create table if not exists public.fazenda_dados_restritos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  sistema text,
  usuario_service text,
  senha_service text,
  numero_licenca text,
  observacoes_restritas text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique (fazenda_id)
);

alter table public.fazenda_dados_restritos enable row level security;

drop policy if exists "fazenda_dados_restritos_select_admin" on public.fazenda_dados_restritos;
drop policy if exists "fazenda_dados_restritos_insert_admin" on public.fazenda_dados_restritos;
drop policy if exists "fazenda_dados_restritos_update_admin" on public.fazenda_dados_restritos;
drop policy if exists "fazenda_dados_restritos_delete_admin" on public.fazenda_dados_restritos;
create policy "fazenda_dados_restritos_select_admin" on public.fazenda_dados_restritos for select using (public.can_write_fazenda(fazenda_id));
create policy "fazenda_dados_restritos_insert_admin" on public.fazenda_dados_restritos for insert with check (public.can_write_fazenda(fazenda_id));
create policy "fazenda_dados_restritos_update_admin" on public.fazenda_dados_restritos for update using (public.can_write_fazenda(fazenda_id)) with check (public.can_write_fazenda(fazenda_id));
create policy "fazenda_dados_restritos_delete_admin" on public.fazenda_dados_restritos for delete using (public.can_write_fazenda(fazenda_id));

alter table public.fazenda_dados_restritos
alter column sistema drop default;

create index if not exists fazenda_dados_restritos_fazenda_idx on public.fazenda_dados_restritos(fazenda_id);

-- V3.29: painel gerencial de usuarios e controle de perfis
alter table public.profiles
add column if not exists app_role text not null default 'user',
add column if not exists ativo boolean not null default true;

update public.profiles
set app_role = 'user'
where app_role is null
   or app_role = ''
   or app_role not in ('user', 'admin', 'super_admin');

update public.profiles
set ativo = true
where ativo is null;

do $$
begin
  alter table public.profiles
    add constraint profiles_app_role_check
    check (app_role in ('user', 'admin', 'super_admin'));
exception
  when duplicate_object then null;
end $$;

create or replace function public.user_app_role(target_user_id uuid default auth.uid())
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (
      select p.app_role
      from public.profiles p
      where p.id = target_user_id
      limit 1
    ),
    'user'
  )
$$;

create or replace function public.user_profile_active(target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (
      select p.ativo
      from public.profiles p
      where p.id = target_user_id
      limit 1
    ),
    true
  )
$$;

create or replace function public.is_app_admin(target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.user_profile_active(target_user_id)
     and public.user_app_role(target_user_id) in ('admin', 'super_admin')
$$;

create or replace function public.can_access_central(target_central text, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select case
    when target_user_id is null then false
    when not public.user_profile_active(target_user_id) then false
    when public.user_empresa_acesso(target_user_id) = 'Urus' then true
    else coalesce(nullif(target_central, ''), 'Outra / Não informado') = public.user_empresa_acesso(target_user_id)
  end
$$;

grant execute on function public.user_app_role(uuid) to authenticated;
grant execute on function public.user_profile_active(uuid) to authenticated;
grant execute on function public.is_app_admin(uuid) to authenticated;
grant execute on function public.can_access_central(text, uuid) to authenticated;

drop policy if exists "profiles_select_authenticated" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
drop policy if exists "profiles_update_admin" on public.profiles;
create policy "profiles_select_authenticated" on public.profiles for select using (auth.uid() is not null);
create policy "profiles_insert_own" on public.profiles for insert with check (
  auth.uid() = id
  and app_role = 'user'
  and ativo = true
);
create policy "profiles_update_own" on public.profiles for update using (false) with check (false);
create policy "profiles_update_admin" on public.profiles for update using (public.is_app_admin()) with check (public.is_app_admin());

create table if not exists public.admin_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  target_user_id uuid references auth.users(id) on delete set null,
  acao text not null,
  detalhes jsonb not null default '{}'::jsonb,
  created_at timestamptz default now()
);

alter table public.admin_logs enable row level security;

drop policy if exists "admin_logs_select_admin" on public.admin_logs;
drop policy if exists "admin_logs_insert_admin" on public.admin_logs;
create policy "admin_logs_select_admin" on public.admin_logs for select using (public.is_app_admin());
create policy "admin_logs_insert_admin" on public.admin_logs for insert with check (public.is_app_admin() and actor_id = auth.uid());

create index if not exists admin_logs_created_idx on public.admin_logs(created_at desc);
create index if not exists admin_logs_target_idx on public.admin_logs(target_user_id, created_at desc);

create or replace function public.promote_first_admin()
returns public.profiles
language plpgsql
security definer
set search_path = public
as $$
declare
  current_uid uuid := auth.uid();
  auth_email text;
  auth_name text;
  result public.profiles;
begin
  if current_uid is null then
    raise exception 'Usuario nao autenticado.';
  end if;

  if exists (
    select 1
    from public.profiles p
    where p.app_role in ('admin', 'super_admin')
      and p.ativo = true
  ) then
    raise exception 'Ja existe administrador configurado.';
  end if;

  select u.email, coalesce(u.raw_user_meta_data->>'nome', u.raw_user_meta_data->>'name', split_part(u.email, '@', 1))
  into auth_email, auth_name
  from auth.users u
  where u.id = current_uid;

  insert into public.profiles (id, email, nome, empresa_acesso, app_role, ativo, created_at, updated_at)
  values (current_uid, auth_email, coalesce(auth_name, 'Administrador'), 'Urus', 'super_admin', true, now(), now())
  on conflict (id) do update set
    email = coalesce(public.profiles.email, excluded.email),
    nome = coalesce(public.profiles.nome, excluded.nome),
    empresa_acesso = 'Urus',
    app_role = 'super_admin',
    ativo = true,
    updated_at = now()
  returning * into result;

  insert into public.admin_logs (actor_id, target_user_id, acao, detalhes)
  values (current_uid, current_uid, 'promote_first_admin', '{"role":"super_admin"}'::jsonb);

  return result;
end;
$$;

grant execute on function public.promote_first_admin() to authenticated;

-- V3.15: isolamento real por fazenda
-- A central do usuario limita criacao/edicao, mas nao libera leitura global.
-- Fazendas e dados vinculados so aparecem para proprietario ou membro liberado.
create or replace function public.can_view_fazenda(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.user_profile_active(target_user_id)
     and public.farm_role(target_fazenda_id, target_user_id) is not null
$$;

grant execute on function public.can_view_fazenda(uuid, uuid) to authenticated;

create table if not exists public.external_integration_links (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  external_request_id text not null,
  external_demand_id text,
  entity_type text not null,
  entity_id uuid not null,
  payload jsonb not null default '{}'::jsonb,
  status text not null default 'completed',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint external_integration_links_provider_check check (length(trim(provider)) > 0),
  constraint external_integration_links_request_check check (length(trim(external_request_id)) > 0),
  constraint external_integration_links_entity_type_check check (entity_type in ('fazenda','equipamento','visita','checklist','evidencia')),
  constraint external_integration_links_status_check check (status in ('pending','processing','completed','failed','cancelled'))
);

alter table public.external_integration_links enable row level security;

grant select on table public.external_integration_links to authenticated;
grant select, insert, update, delete on table public.external_integration_links to service_role;

drop policy if exists "external integration links read related farms" on public.external_integration_links;
create policy "external integration links read related farms"
on public.external_integration_links
for select
to authenticated
using (
  public.is_app_admin()
  or (
    entity_type = 'fazenda'
    and public.can_view_fazenda(entity_id)
  )
);

create unique index if not exists external_integration_links_provider_request_uidx
  on public.external_integration_links(provider, external_request_id);

create index if not exists external_integration_links_provider_demand_idx
  on public.external_integration_links(provider, external_demand_id)
  where external_demand_id is not null;

create index if not exists external_integration_links_entity_idx
  on public.external_integration_links(entity_type, entity_id);

-- V3.31: grupos de usuarios para compartilhamento dinamico de fazendas
create table if not exists public.grupos_acesso (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  identificador text not null unique,
  central text not null,
  descricao text,
  ativo boolean not null default true,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint grupos_acesso_nome_check check (length(trim(nome)) between 2 and 80),
  constraint grupos_acesso_identificador_check check (
    identificador = lower(trim(identificador))
    and identificador ~ '^[a-z0-9][a-z0-9._@-]{2,79}$'
  ),
  constraint grupos_acesso_central_check check (central in ('Alta Genetics', 'Genex Brasil', 'Urus'))
);

create table if not exists public.grupo_usuarios (
  id uuid primary key default gen_random_uuid(),
  grupo_id uuid not null references public.grupos_acesso(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null default 'viewer',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint grupo_usuarios_role_check check (role in ('viewer', 'admin')),
  unique (grupo_id, user_id)
);

alter table public.grupo_usuarios add column if not exists role text;
update public.grupo_usuarios set role = 'admin' where role is null;
alter table public.grupo_usuarios alter column role set default 'viewer';
alter table public.grupo_usuarios alter column role set not null;
do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.grupo_usuarios'::regclass
      and conname = 'grupo_usuarios_role_check'
  ) then
    alter table public.grupo_usuarios
      add constraint grupo_usuarios_role_check check (role in ('viewer', 'admin'));
  end if;
end
$$;

create table if not exists public.fazenda_grupos (
  id uuid primary key default gen_random_uuid(),
  fazenda_id uuid not null references public.fazendas(id) on delete cascade,
  grupo_id uuid not null references public.grupos_acesso(id) on delete cascade,
  role text not null default 'viewer',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint fazenda_grupos_role_check check (role in ('viewer', 'admin')),
  unique (fazenda_id, grupo_id)
);

create index if not exists grupos_acesso_central_idx on public.grupos_acesso(central, ativo, nome);
create index if not exists grupo_usuarios_user_idx on public.grupo_usuarios(user_id, grupo_id);
create index if not exists fazenda_grupos_grupo_idx on public.fazenda_grupos(grupo_id, fazenda_id);
create index if not exists fazenda_grupos_fazenda_idx on public.fazenda_grupos(fazenda_id, grupo_id);

alter table public.grupos_acesso enable row level security;
alter table public.grupo_usuarios enable row level security;
alter table public.fazenda_grupos enable row level security;

revoke all on table public.grupos_acesso from anon;
revoke all on table public.grupo_usuarios from anon;
revoke all on table public.fazenda_grupos from anon;
grant select, insert, update on table public.grupos_acesso to authenticated;
grant select, insert, delete on table public.grupo_usuarios to authenticated;
grant update (role) on table public.grupo_usuarios to authenticated;
grant select, insert, update, delete on table public.fazenda_grupos to authenticated;

drop policy if exists "grupos_acesso_select_central" on public.grupos_acesso;
drop policy if exists "grupos_acesso_insert_admin" on public.grupos_acesso;
drop policy if exists "grupos_acesso_update_admin" on public.grupos_acesso;
create policy "grupos_acesso_select_central" on public.grupos_acesso for select to authenticated
using (public.can_access_central(central) and (ativo or public.is_app_admin()));
create policy "grupos_acesso_insert_admin" on public.grupos_acesso for insert to authenticated
with check (public.is_app_admin() and public.can_access_central(central) and created_by = (select auth.uid()));
create policy "grupos_acesso_update_admin" on public.grupos_acesso for update to authenticated
using (public.is_app_admin() and public.can_access_central(central))
with check (public.is_app_admin() and public.can_access_central(central));

drop policy if exists "grupo_usuarios_select_central" on public.grupo_usuarios;
drop policy if exists "grupo_usuarios_insert_admin" on public.grupo_usuarios;
drop policy if exists "grupo_usuarios_update_admin" on public.grupo_usuarios;
drop policy if exists "grupo_usuarios_delete_admin" on public.grupo_usuarios;
create policy "grupo_usuarios_select_central" on public.grupo_usuarios for select to authenticated
using (exists (select 1 from public.grupos_acesso g where g.id = grupo_id and public.can_access_central(g.central) and (g.ativo or public.is_app_admin())));
create policy "grupo_usuarios_insert_admin" on public.grupo_usuarios for insert to authenticated
with check (
  public.is_app_admin() and created_by = (select auth.uid()) and exists (
    select 1 from public.grupos_acesso g join public.profiles p on p.id = user_id
    where g.id = grupo_id and public.can_access_central(g.central) and g.ativo and p.ativo
      and (p.empresa_acesso = 'Urus' or p.empresa_acesso = g.central)
  )
);
create policy "grupo_usuarios_update_admin" on public.grupo_usuarios for update to authenticated
using (
  public.is_app_admin() and exists (
    select 1 from public.grupos_acesso g
    where g.id = grupo_id and public.can_access_central(g.central)
  )
)
with check (
  public.is_app_admin() and exists (
    select 1 from public.grupos_acesso g join public.profiles p on p.id = user_id
    where g.id = grupo_id and public.can_access_central(g.central) and g.ativo and p.ativo
      and (p.empresa_acesso = 'Urus' or p.empresa_acesso = g.central)
  )
);
create policy "grupo_usuarios_delete_admin" on public.grupo_usuarios for delete to authenticated
using (public.is_app_admin() and exists (select 1 from public.grupos_acesso g where g.id = grupo_id and public.can_access_central(g.central)));

drop policy if exists "fazenda_grupos_select_access" on public.fazenda_grupos;
drop policy if exists "fazenda_grupos_insert_owner" on public.fazenda_grupos;
drop policy if exists "fazenda_grupos_update_owner" on public.fazenda_grupos;
drop policy if exists "fazenda_grupos_delete_owner" on public.fazenda_grupos;
create policy "fazenda_grupos_select_access" on public.fazenda_grupos for select to authenticated
using (public.can_view_fazenda(fazenda_id));
create policy "fazenda_grupos_insert_owner" on public.fazenda_grupos for insert to authenticated
with check (
  public.is_fazenda_owner(fazenda_id) and created_by = (select auth.uid()) and exists (
    select 1 from public.fazendas f join public.grupos_acesso g on g.id = grupo_id
    where f.id = fazenda_id and g.ativo and (g.central = 'Urus' or g.central = f.central)
  )
);
create policy "fazenda_grupos_update_owner" on public.fazenda_grupos for update to authenticated
using (public.is_fazenda_owner(fazenda_id))
with check (
  public.is_fazenda_owner(fazenda_id) and exists (
    select 1 from public.fazendas f join public.grupos_acesso g on g.id = grupo_id
    where f.id = fazenda_id and g.ativo and (g.central = 'Urus' or g.central = f.central)
  )
);
create policy "fazenda_grupos_delete_owner" on public.fazenda_grupos for delete to authenticated
using (public.is_fazenda_owner(fazenda_id));

create or replace function public.farm_role(target_fazenda_id uuid, target_user_id uuid default auth.uid())
returns text language sql stable security definer set search_path = public as $$
  select case
    when target_user_id is null then null
    when exists (select 1 from public.fazendas f where f.id = target_fazenda_id and f.user_id = target_user_id) then 'owner'
    when exists (
      select 1 from public.fazenda_membros m
      where m.fazenda_id = target_fazenda_id and m.user_id = target_user_id and m.role = 'admin'
    ) or exists (
      select 1 from public.fazenda_grupos fg
      join public.grupos_acesso g on g.id = fg.grupo_id and g.ativo
      join public.fazendas f on f.id = fg.fazenda_id and (g.central = 'Urus' or g.central = f.central)
      join public.grupo_usuarios gu on gu.grupo_id = g.id and gu.user_id = target_user_id
      join public.profiles p on p.id = gu.user_id and p.ativo
      where fg.fazenda_id = target_fazenda_id and fg.role = 'admin'
        and gu.role = 'admin'
        and (p.empresa_acesso = 'Urus' or p.empresa_acesso = g.central)
    ) then 'admin'
    when exists (
      select 1 from public.fazenda_membros m
      where m.fazenda_id = target_fazenda_id and m.user_id = target_user_id
    ) or exists (
      select 1 from public.fazenda_grupos fg
      join public.grupos_acesso g on g.id = fg.grupo_id and g.ativo
      join public.fazendas f on f.id = fg.fazenda_id and (g.central = 'Urus' or g.central = f.central)
      join public.grupo_usuarios gu on gu.grupo_id = g.id and gu.user_id = target_user_id
      join public.profiles p on p.id = gu.user_id and p.ativo
      where fg.fazenda_id = target_fazenda_id
        and (p.empresa_acesso = 'Urus' or p.empresa_acesso = g.central)
    ) then 'viewer'
    else null
  end
$$;

revoke all on function public.farm_role(uuid, uuid) from public;
grant execute on function public.farm_role(uuid, uuid) to authenticated;

-- Painel administrativo de licencas e credenciais restritas.
create or replace function public.list_admin_license_credentials()
returns table (
  id uuid,
  fazenda_id uuid,
  fazenda_nome text,
  central text,
  cidade text,
  estado_uf text,
  sistema text,
  usuario_service text,
  senha_service text,
  numero_licenca text,
  updated_at timestamptz,
  license_usage_count bigint
)
language plpgsql
stable
security definer
set search_path = pg_catalog, public
as $$
begin
  if auth.uid() is null or not public.is_app_admin(auth.uid()) then
    raise exception 'Acesso administrativo necessario.' using errcode = '42501';
  end if;

  return query
  select
    coalesce(r.id, f.id) as id,
    f.id as fazenda_id,
    f.nome as fazenda_nome,
    f.central,
    f.cidade,
    f.estado_uf,
    r.sistema,
    r.usuario_service,
    r.senha_service,
    r.numero_licenca,
    r.updated_at,
    case
      when nullif(regexp_replace(lower(trim(coalesce(r.numero_licenca, ''))), '[^[:alnum:]]', '', 'g'), '') is null then 0::bigint
      else count(*) over (
        partition by nullif(regexp_replace(lower(trim(coalesce(r.numero_licenca, ''))), '[^[:alnum:]]', '', 'g'), '')
      )
    end as license_usage_count
  from public.fazendas f
  left join public.fazenda_dados_restritos r on r.fazenda_id = f.id
  where public.can_access_central(f.central, auth.uid())
  order by
    (nullif(trim(coalesce(r.numero_licenca, '')), '') is null) desc,
    (nullif(trim(coalesce(r.sistema, '')), '') is null) desc,
    lower(f.nome);
end;
$$;

comment on function public.list_admin_license_credentials() is
  'Lista todas as fazendas e suas credenciais restritas somente para administradores, respeitando o acesso por central.';

revoke all on function public.list_admin_license_credentials() from public;
revoke all on function public.list_admin_license_credentials() from anon;
revoke all on function public.list_admin_license_credentials() from authenticated;
grant execute on function public.list_admin_license_credentials() to authenticated;

-- Edicao administrativa centralizada de licencas e credenciais restritas.
create or replace function public.save_admin_license_credentials(
  p_fazenda_id uuid,
  p_sistema text,
  p_usuario_service text,
  p_senha_service text,
  p_numero_licenca text
)
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  target_central text;
  saved_id uuid;
begin
  if auth.uid() is null or not public.is_app_admin(auth.uid()) then
    raise exception 'Acesso administrativo necessario.' using errcode = '42501';
  end if;

  select f.central into target_central
  from public.fazendas f
  where f.id = p_fazenda_id;

  if not found then
    raise exception 'Fazenda nao encontrada.' using errcode = 'P0002';
  end if;

  if not public.can_access_central(target_central, auth.uid()) then
    raise exception 'Acesso a central da fazenda nao autorizado.' using errcode = '42501';
  end if;

  insert into public.fazenda_dados_restritos (
    user_id, fazenda_id, sistema, usuario_service, senha_service, numero_licenca, updated_at
  )
  values (
    auth.uid(), p_fazenda_id, coalesce(btrim(p_sistema), ''),
    coalesce(btrim(p_usuario_service), ''), coalesce(p_senha_service, ''),
    coalesce(btrim(p_numero_licenca), ''), now()
  )
  on conflict (fazenda_id) do update
  set sistema = excluded.sistema,
      usuario_service = excluded.usuario_service,
      senha_service = excluded.senha_service,
      numero_licenca = excluded.numero_licenca,
      updated_at = now()
  returning id into saved_id;

  return saved_id;
end;
$$;

comment on function public.save_admin_license_credentials(uuid, text, text, text, text) is
  'Atualiza credenciais restritas por um administrador, respeitando o acesso da conta a central da fazenda.';

revoke all on function public.save_admin_license_credentials(uuid, text, text, text, text) from public;
revoke all on function public.save_admin_license_credentials(uuid, text, text, text, text) from anon;
revoke all on function public.save_admin_license_credentials(uuid, text, text, text, text) from authenticated;
grant execute on function public.save_admin_license_credentials(uuid, text, text, text, text) to authenticated;
