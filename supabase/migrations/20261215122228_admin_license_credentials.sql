-- Consulta administrativa centralizada de licencas e credenciais restritas do ControlTech.
-- A validacao e feita no banco para que a protecao nao dependa apenas da interface.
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
    r.id,
    r.fazenda_id,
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
  from public.fazenda_dados_restritos r
  join public.fazendas f on f.id = r.fazenda_id
  where public.can_access_central(f.central, auth.uid())
  order by
    (nullif(trim(coalesce(r.numero_licenca, '')), '') is null),
    lower(f.nome),
    r.updated_at desc;
end;
$$;

comment on function public.list_admin_license_credentials() is
  'Lista licencas e credenciais restritas somente para administradores, respeitando o acesso por central.';

revoke all on function public.list_admin_license_credentials() from public;
revoke all on function public.list_admin_license_credentials() from anon;
revoke all on function public.list_admin_license_credentials() from authenticated;
grant execute on function public.list_admin_license_credentials() to authenticated;
