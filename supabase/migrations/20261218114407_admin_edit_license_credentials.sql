-- Permite que administradores atualizem as credenciais de qualquer fazenda
-- acessivel para a sua central, sem depender do vinculo individual da fazenda.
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

  select f.central
    into target_central
  from public.fazendas f
  where f.id = p_fazenda_id;

  if not found then
    raise exception 'Fazenda nao encontrada.' using errcode = 'P0002';
  end if;

  if not public.can_access_central(target_central, auth.uid()) then
    raise exception 'Acesso a central da fazenda nao autorizado.' using errcode = '42501';
  end if;

  insert into public.fazenda_dados_restritos (
    user_id,
    fazenda_id,
    sistema,
    usuario_service,
    senha_service,
    numero_licenca,
    updated_at
  )
  values (
    auth.uid(),
    p_fazenda_id,
    coalesce(btrim(p_sistema), ''),
    coalesce(btrim(p_usuario_service), ''),
    coalesce(p_senha_service, ''),
    coalesce(btrim(p_numero_licenca), ''),
    now()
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
