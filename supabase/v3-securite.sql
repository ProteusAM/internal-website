-- =====================================================================
--  ProteusBoard — mise à jour v3 : renforcement de la sécurité
--
--  À exécuter APRÈS schema.sql et v2.sql, dans Supabase > SQL Editor > Run.
--  Ne supprime aucune donnée. Peut être relancé sans risque.
--  À relancer aussi si vous relancez schema.sql un jour.
--
--  Test après exécution :
--    1. Invitez une adresse de test (page Membres).
--    2. Connectez-vous avec elle par « Recevoir un lien de connexion ».
--    3. La connexion doit fonctionner, puis « Mot de passe » doit permettre
--       d'en définir un.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Création de compte réservée aux adresses invitées
--    (Correctif v3.1 : la première version refusait tout compte avec mot
--    de passe, or Supabase en attribue un temporaire même aux comptes créés
--    par lien e-mail : plus aucun nouveau membre ne pouvait se connecter.)
--    La preuve de possession de la boîte mail vient du réglage
--    « Confirm email », obligatoire : un compte non confirmé ne peut pas se
--    connecter, et le lien e-mail efface tout mot de passe posé avant.
-- ---------------------------------------------------------------------
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare inv public.invitations;
begin
  select * into inv from public.invitations where email = lower(new.email);
  if not found then
    raise exception 'Inscription refusée : % n''a pas été invité·e', new.email;
  end if;
  insert into public.profiles (id, email, nom, role, pole)
  values (new.id, lower(new.email),
          coalesce(nullif(inv.nom, ''), split_part(new.email, '@', 1)),
          inv.role, inv.pole);
  delete from public.invitations where email = inv.email;
  return new;
end $$;

-- ---------------------------------------------------------------------
-- 2. Invitations retirées du temps réel
--    Les suppressions sont diffusées à tous les connectés sans passer par
--    les règles d'accès ; la clé de cette table est l'adresse e-mail.
-- ---------------------------------------------------------------------
do $$
begin
  alter publication supabase_realtime drop table public.invitations;
exception when undefined_object then null;  -- déjà retirée
end $$;

-- ---------------------------------------------------------------------
-- 3. Profils
--    - la colonne is_president ne change que via set_president (présidence) ;
--    - personne ne modifie ni ne supprime un profil supérieur au sien ;
--    - droits colonne par colonne réappliqués (is_president invisible).
-- ---------------------------------------------------------------------
create or replace function public.guard_profile() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return new; end if;  -- SQL Editor / admin
  if new.id <> old.id or new.email is distinct from old.email then
    raise exception 'Ce champ ne peut pas être modifié';
  end if;
  if new.is_president is distinct from old.is_president and not public.is_president() then
    raise exception 'Action réservée à la présidence';
  end if;
  if old.role > public.my_role() and not public.is_president() then
    raise exception 'Impossible de modifier un profil supérieur au vôtre';
  end if;
  if new.role <> old.role and public.my_role() < 4 then
    raise exception 'Seul le Board peut changer un profil d''accès';
  end if;
  return new;
end $$;

drop policy if exists pf_delete on public.profiles;
create policy pf_delete on public.profiles for delete to authenticated
  using (public.can_edit('membres') and id <> auth.uid() and role <= public.my_role());

revoke all on public.profiles from authenticated;
grant select (id, email, nom, role, pole, promo, cotisation, statut, created_at) on public.profiles to authenticated;
grant update (nom, role, pole, promo, cotisation, statut) on public.profiles to authenticated;
grant delete on public.profiles to authenticated;

-- ---------------------------------------------------------------------
-- 4. Documents de projet : types de fichiers autorisés
--    Empêche de déposer une page web (HTML, SVG) qui s'afficherait comme
--    un site à l'ouverture. Les fichiers sans type reconnu (CATIA, etc.)
--    passent en application/octet-stream et sont téléchargés.
-- ---------------------------------------------------------------------
update storage.buckets set allowed_mime_types = array[
  'application/pdf',
  'image/png', 'image/jpeg', 'image/webp', 'image/gif',
  'text/plain', 'text/csv',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-excel',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'application/vnd.ms-powerpoint',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'application/vnd.oasis.opendocument.text',
  'application/vnd.oasis.opendocument.spreadsheet',
  'application/vnd.oasis.opendocument.presentation',
  'application/zip', 'application/x-zip-compressed',
  'application/octet-stream'
] where id = 'project-docs';

-- ---------------------------------------------------------------------
-- 5. Fonctions SQL : plus d'appel possible sans être connecté
--    (toutes vérifiaient déjà la connexion ; on ferme la porte par principe)
-- ---------------------------------------------------------------------
revoke execute on all functions in schema public from public, anon;
grant execute on function public.my_role(), public.page_level(text, text),
  public.can_view(text), public.can_edit(text), public.dashboard_stats(),
  public.is_president(), public.presidence_list(), public.set_president(uuid, boolean),
  public.annuaire(), public.is_project_member(uuid), public.is_project_lead(uuid),
  public.can_see_project(uuid), public.can_manage_project(uuid),
  public.can_work_project(uuid), public.project_team(uuid), public.safe_uuid(text)
  to authenticated;
