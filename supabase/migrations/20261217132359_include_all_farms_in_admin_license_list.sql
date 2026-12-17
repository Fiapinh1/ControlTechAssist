-- Inclui no painel gerencial todas as fazendas acessiveis ao administrador,
-- mesmo quando os dados restritos ainda nao foram cadastrados.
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
