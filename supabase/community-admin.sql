create table if not exists public.staff_roles (
	user_id uuid not null references auth.users(id) on delete cascade,
	role text not null check (role in ('owner', 'administrator', 'moderator', 'event_manager', 'announcement_manager')),
	assigned_by uuid references auth.users(id) on delete set null,
	assigned_at timestamptz not null default now(),
	primary key (user_id, role)
);

alter table public.staff_roles
	add column if not exists display_name text not null default '';

create table if not exists public.community_players (
	id uuid primary key default gen_random_uuid(),
	minecraft_name text not null unique,
	minecraft_uuid text unique,
	notes text not null default '',
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now()
);

create table if not exists public.moderation_cases (
	id uuid primary key default gen_random_uuid(),
	player_id uuid not null references public.community_players(id) on delete restrict,
	action text not null check (action in ('warning', 'ban')),
	reason text not null,
	expires_at timestamptz,
	status text not null default 'active' check (status in ('active', 'expired', 'revoked')),
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now()
);

create table if not exists public.community_announcements (
	id uuid primary key default gen_random_uuid(),
	title text not null,
	body text not null,
	published boolean not null default false,
	published_at timestamptz,
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now()
);

create table if not exists public.community_story_settings (
	id uuid primary key default gen_random_uuid(),
	intro_title text not null default 'Every world has a beginning.',
	intro_text text not null default '',
	status_title text not null default 'Story coming soon',
	status_text text not null default '',
	updated_by uuid references auth.users(id) on delete set null,
	updated_at timestamptz not null default now()
);

create table if not exists public.community_story_episodes (
	id uuid primary key default gen_random_uuid(),
	episode_number integer not null check (episode_number > 0),
	title text not null,
	description text not null default '',
	video_url text not null,
	sort_order integer not null default 0,
	published boolean not null default false,
	published_at timestamptz,
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now(),
	unique (episode_number)
);

create table if not exists public.community_events (
	id uuid primary key default gen_random_uuid(),
	title text not null,
	description text not null default '',
	rules text not null default '',
	category text not null default 'community' check (category in ('community', 'pvp', 'building', 'survival', 'special', 'maintenance')),
	banner_url text,
	starts_at timestamptz not null,
	ends_at timestamptz,
	host text not null default '',
	location text not null default '',
	coordinates text not null default '',
	requirements text not null default '',
	capacity integer check (capacity is null or capacity > 0),
	registration_open boolean not null default true,
	participant_count integer not null default 0,
	results text not null default '',
	published boolean not null default false,
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now(),
	check (ends_at is null or ends_at >= starts_at)
);

alter table public.community_events
	add column if not exists rules text not null default '',
	add column if not exists category text not null default 'community' check (category in ('community', 'pvp', 'building', 'survival', 'special', 'maintenance')),
	add column if not exists banner_url text,
	add column if not exists host text not null default '',
	add column if not exists location text not null default '',
	add column if not exists coordinates text not null default '',
	add column if not exists requirements text not null default '',
	add column if not exists capacity integer check (capacity is null or capacity > 0),
	add column if not exists registration_open boolean not null default true,
	add column if not exists participant_count integer not null default 0,
	add column if not exists results text not null default '';

create table if not exists public.community_story_moments (
	id uuid primary key default gen_random_uuid(),
	title text not null,
	description text not null default '',
	event_id uuid references public.community_events(id) on delete set null,
	moment_at timestamptz,
	published boolean not null default false,
	published_at timestamptz,
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now()
);

create table if not exists public.community_event_participants (
	id uuid primary key default gen_random_uuid(),
	event_id uuid not null references public.community_events(id) on delete cascade,
	minecraft_name text not null,
	added_by uuid references auth.users(id) on delete set null,
	added_at timestamptz not null default now(),
	check (length(btrim(minecraft_name)) between 1 and 16)
);

create unique index if not exists community_event_participants_name_per_event
	on public.community_event_participants (event_id, lower(minecraft_name));

create table if not exists public.community_polls (
	id uuid primary key default gen_random_uuid(),
	title text not null,
	description text not null default '',
	is_open boolean not null default false,
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now()
);

create table if not exists public.community_poll_options (
	id uuid primary key default gen_random_uuid(),
	poll_id uuid not null references public.community_polls(id) on delete cascade,
	label text not null,
	sort_order integer not null default 0,
	unique (poll_id, id),
	unique (poll_id, label)
);

create table if not exists public.community_poll_votes (
	poll_id uuid not null references public.community_polls(id) on delete cascade,
	voter_id uuid not null,
	option_id uuid not null,
	created_at timestamptz not null default now(),
	primary key (poll_id, voter_id),
	foreign key (poll_id, option_id)
		references public.community_poll_options(poll_id, id)
		on delete cascade
);

create table if not exists public.community_profiles (
	id uuid primary key default gen_random_uuid(),
	player_id uuid not null unique references public.community_players(id) on delete cascade,
	display_name text not null,
	bio text not null default '',
	avatar_url text,
	is_public boolean not null default false,
	updated_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now(),
	updated_at timestamptz not null default now()
);

create table if not exists public.admin_audit_logs (
	id bigint generated always as identity primary key,
	actor_id uuid references auth.users(id) on delete set null,
	table_name text not null,
	operation text not null check (operation in ('INSERT', 'UPDATE', 'DELETE')),
	record_key text,
	old_data jsonb,
	new_data jsonb,
	occurred_at timestamptz not null default now()
);

create table if not exists public.community_database_backups (
	id uuid primary key default gen_random_uuid(),
	label text not null default 'Automatic database backup',
	snapshot jsonb not null,
	backup_kind text not null default 'periodic' check (backup_kind in ('periodic', 'manual', 'important')),
	change_summary text not null default '',
	previous_backup_id uuid references public.community_database_backups(id) on delete set null,
	differences jsonb not null default '[]'::jsonb,
	size_bytes integer not null default 0,
	created_by uuid references auth.users(id) on delete set null,
	created_at timestamptz not null default now()
);

alter table public.community_database_backups
	add column if not exists backup_kind text not null default 'periodic',
	add column if not exists change_summary text not null default '',
	add column if not exists previous_backup_id uuid references public.community_database_backups(id) on delete set null,
	add column if not exists differences jsonb not null default '[]'::jsonb,
	add column if not exists size_bytes integer not null default 0;

grant usage on schema public to anon, authenticated;

create or replace function public.has_staff_role(required_roles text[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
	select exists (
		select 1
		from public.staff_roles
		where user_id = auth.uid()
			and role = any(required_roles)
	);
$$;

revoke all on function public.has_staff_role(text[]) from public;
grant execute on function public.has_staff_role(text[]) to anon, authenticated;

alter table public.staff_roles enable row level security;
alter table public.community_players enable row level security;
alter table public.moderation_cases enable row level security;
alter table public.community_announcements enable row level security;
alter table public.community_events enable row level security;
alter table public.community_story_settings enable row level security;
alter table public.community_story_episodes enable row level security;
alter table public.community_story_moments enable row level security;
alter table public.community_event_participants enable row level security;
alter table public.community_polls enable row level security;
alter table public.community_poll_options enable row level security;
alter table public.community_poll_votes enable row level security;
alter table public.community_profiles enable row level security;
alter table public.admin_audit_logs enable row level security;
alter table public.community_database_backups enable row level security;

revoke all on table public.staff_roles, public.community_players, public.moderation_cases,
	public.community_announcements, public.community_events, public.community_polls,
	public.community_event_participants,
	public.community_poll_options, public.community_poll_votes, public.community_profiles,
	public.community_story_settings, public.community_story_episodes, public.community_story_moments,
	public.community_database_backups,
	public.admin_audit_logs from public, anon, authenticated;

grant select on public.staff_roles to authenticated;
grant select, insert, update, delete on public.community_players to authenticated;
grant select, insert, update, delete on public.moderation_cases to authenticated;
grant select on public.community_announcements, public.community_events to anon, authenticated;
grant insert, update, delete on public.community_announcements, public.community_events to authenticated;
grant select on public.community_story_settings, public.community_story_episodes, public.community_story_moments to anon, authenticated;
grant insert, update, delete on public.community_story_settings, public.community_story_episodes, public.community_story_moments to authenticated;
grant select, delete on public.community_event_participants to authenticated;
grant select, insert, update, delete on public.community_polls, public.community_poll_options to authenticated;
grant select on public.community_profiles to anon, authenticated;
grant insert, update, delete on public.community_profiles to authenticated;
grant select on public.admin_audit_logs to authenticated;
grant select on public.community_database_backups to authenticated;

drop policy if exists "staff can read own roles" on public.staff_roles;
create policy "staff can read own roles" on public.staff_roles
	for select to authenticated
	using (user_id = auth.uid() or public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "owners view all staff roles" on public.staff_roles;
create policy "owners view all staff roles" on public.staff_roles
	for select to authenticated
	using (public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "staff manage community players" on public.community_players;
create policy "staff manage community players" on public.community_players
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'moderator']))
	with check (public.has_staff_role(array['owner', 'administrator', 'moderator']));

drop policy if exists "staff manage moderation cases" on public.moderation_cases;
create policy "staff manage moderation cases" on public.moderation_cases
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'moderator']))
	with check (public.has_staff_role(array['owner', 'administrator', 'moderator']));

drop policy if exists "public and staff read announcements" on public.community_announcements;
create policy "public and staff read announcements" on public.community_announcements
	for select to anon, authenticated
	using (
		published
		or public.has_staff_role(array['owner', 'administrator', 'announcement_manager'])
	);

drop policy if exists "announcement staff manage announcements" on public.community_announcements;
create policy "announcement staff manage announcements" on public.community_announcements
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']))
	with check (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']));

drop policy if exists "public and staff read story" on public.community_story_settings;
create policy "public and staff read story" on public.community_story_settings
	for select to anon, authenticated
	using (true);

drop policy if exists "story staff manage settings" on public.community_story_settings;
create policy "story staff manage settings" on public.community_story_settings
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']))
	with check (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']));

drop policy if exists "public and staff read story episodes" on public.community_story_episodes;
create policy "public and staff read story episodes" on public.community_story_episodes
	for select to anon, authenticated
	using (published or public.has_staff_role(array['owner', 'administrator', 'announcement_manager']));

drop policy if exists "story staff manage episodes" on public.community_story_episodes;
create policy "story staff manage episodes" on public.community_story_episodes
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']))
	with check (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']));

drop policy if exists "public and staff read story moments" on public.community_story_moments;
create policy "public and staff read story moments" on public.community_story_moments
	for select to anon, authenticated
	using (published or public.has_staff_role(array['owner', 'administrator', 'announcement_manager']));

drop policy if exists "story staff manage moments" on public.community_story_moments;
create policy "story staff manage moments" on public.community_story_moments
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']))
	with check (public.has_staff_role(array['owner', 'administrator', 'announcement_manager']));

drop policy if exists "public and staff read events" on public.community_events;
create policy "public and staff read events" on public.community_events
	for select to anon, authenticated
	using (
		published
		or public.has_staff_role(array['owner', 'administrator', 'event_manager'])
	);

drop policy if exists "event staff manage events" on public.community_events;
create policy "event staff manage events" on public.community_events
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'event_manager']))
	with check (public.has_staff_role(array['owner', 'administrator', 'event_manager']));

drop policy if exists "event staff manage participants" on public.community_event_participants;
create policy "event staff manage participants" on public.community_event_participants
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator', 'event_manager']))
	with check (public.has_staff_role(array['owner', 'administrator', 'event_manager']));

drop policy if exists "public and staff read polls" on public.community_polls;
create policy "public and staff read polls" on public.community_polls
	for select to anon, authenticated
	using (is_open or public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "administrators manage polls" on public.community_polls;
create policy "administrators manage polls" on public.community_polls
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator']))
	with check (public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "public and staff read poll options" on public.community_poll_options;
create policy "public and staff read poll options" on public.community_poll_options
	for select to anon, authenticated
	using (
		exists (
			select 1 from public.community_polls
			where id = poll_id and (is_open or public.has_staff_role(array['owner', 'administrator']))
		)
	);

drop policy if exists "administrators manage poll options" on public.community_poll_options;
create policy "administrators manage poll options" on public.community_poll_options
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator']))
	with check (public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "public and staff read profiles" on public.community_profiles;
create policy "public and staff read profiles" on public.community_profiles
	for select to anon, authenticated
	using (is_public or public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "administrators manage profiles" on public.community_profiles;
create policy "administrators manage profiles" on public.community_profiles
	for all to authenticated
	using (public.has_staff_role(array['owner', 'administrator']))
	with check (public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "administrators read audit logs" on public.admin_audit_logs;
create policy "administrators read audit logs" on public.admin_audit_logs
	for select to authenticated
	using (public.has_staff_role(array['owner', 'administrator']));

drop policy if exists "administrators manage database backups" on public.community_database_backups;
drop policy if exists "primary owner reads database backups" on public.community_database_backups;
create policy "primary owner reads database backups" on public.community_database_backups
	for select to authenticated
	using (auth.uid() = 'a6989de4-506a-4bf0-8275-20b4b8669c05'::uuid);

create or replace function public.compare_community_database_snapshots(p_previous jsonb, p_current jsonb)
returns jsonb
language plpgsql
immutable
set search_path = ''
as $$
declare
	table_name text;
	previous_rows jsonb;
	current_rows jsonb;
	added_count integer;
	removed_count integer;
	updated_count integer;
	differences jsonb := '[]'::jsonb;
begin
	foreach table_name in array array[
		'community_players',
		'moderation_cases',
		'community_announcements',
		'community_story_settings',
		'community_story_episodes',
		'community_events',
		'community_story_moments',
		'community_event_participants',
		'community_polls',
		'community_poll_options',
		'community_poll_votes',
		'community_profiles'
	]
	loop
		previous_rows := coalesce(p_previous -> table_name, '[]'::jsonb);
		current_rows := coalesce(p_current -> table_name, '[]'::jsonb);

		select pg_catalog.count(*) into added_count
		from pg_catalog.jsonb_array_elements(current_rows) as current_row(value)
		where not exists (
			select 1
			from pg_catalog.jsonb_array_elements(previous_rows) as previous_row(value)
			where case
				when table_name = 'community_poll_votes'
					then (previous_row.value ->> 'poll_id') || ':' || (previous_row.value ->> 'voter_id')
				else previous_row.value ->> 'id'
			end = case
				when table_name = 'community_poll_votes'
					then (current_row.value ->> 'poll_id') || ':' || (current_row.value ->> 'voter_id')
				else current_row.value ->> 'id'
			end
		);

		select pg_catalog.count(*) into removed_count
		from pg_catalog.jsonb_array_elements(previous_rows) as previous_row(value)
		where not exists (
			select 1
			from pg_catalog.jsonb_array_elements(current_rows) as current_row(value)
			where case
				when table_name = 'community_poll_votes'
					then (current_row.value ->> 'poll_id') || ':' || (current_row.value ->> 'voter_id')
				else current_row.value ->> 'id'
			end = case
				when table_name = 'community_poll_votes'
					then (previous_row.value ->> 'poll_id') || ':' || (previous_row.value ->> 'voter_id')
				else previous_row.value ->> 'id'
			end
		);

		select pg_catalog.count(*) into updated_count
		from pg_catalog.jsonb_array_elements(previous_rows) as previous_row(value)
		join pg_catalog.jsonb_array_elements(current_rows) as current_row(value)
			on case
				when table_name = 'community_poll_votes'
					then (previous_row.value ->> 'poll_id') || ':' || (previous_row.value ->> 'voter_id')
				else previous_row.value ->> 'id'
			end = case
				when table_name = 'community_poll_votes'
					then (current_row.value ->> 'poll_id') || ':' || (current_row.value ->> 'voter_id')
				else current_row.value ->> 'id'
			end
		where previous_row.value is distinct from current_row.value;

		if added_count + removed_count + updated_count > 0 then
			differences := differences || pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
				'table', table_name,
				'added', added_count,
				'removed', removed_count,
				'updated', updated_count
			));
		end if;
	end loop;
	return differences;
end;
$$;

revoke all on function public.compare_community_database_snapshots(jsonb, jsonb) from public, anon, authenticated;

create or replace function public.create_community_database_backup(
	p_label text default 'Automatic database backup',
	p_backup_kind text default 'periodic',
	p_change_summary text default ''
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
	backup_id uuid;
	previous_backup_id uuid;
	previous_snapshot jsonb;
	snapshot_data jsonb;
	difference_data jsonb;
	final_label text;
	staff_name text;
begin
	if auth.uid() is not null
		and auth.uid() <> 'a6989de4-506a-4bf0-8275-20b4b8669c05'::uuid
		and pg_catalog.pg_trigger_depth() = 0 then
		raise exception 'Only the primary owner can create backups.' using errcode = '42501';
	end if;
	snapshot_data := pg_catalog.jsonb_build_object(
		'community_players', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(p)) from public.community_players p), '[]'::jsonb),
		'moderation_cases', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(m)) from public.moderation_cases m), '[]'::jsonb),
		'community_announcements', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a)) from public.community_announcements a), '[]'::jsonb),
		'community_story_settings', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(s)) from public.community_story_settings s), '[]'::jsonb),
		'community_story_episodes', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(e)) from public.community_story_episodes e), '[]'::jsonb),
		'community_events', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(v)) from public.community_events v), '[]'::jsonb),
		'community_story_moments', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(m)) from public.community_story_moments m), '[]'::jsonb),
		'community_event_participants', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(p)) from public.community_event_participants p), '[]'::jsonb),
		'community_polls', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(p)) from public.community_polls p), '[]'::jsonb),
		'community_poll_options', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(o)) from public.community_poll_options o), '[]'::jsonb),
		'community_poll_votes', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(v)) from public.community_poll_votes v), '[]'::jsonb),
		'community_profiles', coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(p)) from public.community_profiles p), '[]'::jsonb)
	);
	select id, snapshot
	into previous_backup_id, previous_snapshot
	from public.community_database_backups
	order by created_at desc
	limit 1;
	difference_data := case
		when previous_snapshot is null then '[]'::jsonb
		else public.compare_community_database_snapshots(previous_snapshot, snapshot_data)
	end;
	select coalesce(nullif(pg_catalog.btrim(pg_catalog.min(display_name)), ''), 'Staff')
	into staff_name
	from public.staff_roles
	where user_id = auth.uid();

	if p_backup_kind = 'important' then
		final_label := coalesce(nullif(pg_catalog.btrim(p_change_summary), ''), coalesce(nullif(pg_catalog.btrim(p_label), ''), 'Admin panel change'))
			|| ' — ' || staff_name
			|| ' — ' || pg_catalog.to_char(pg_catalog.now(), 'Mon DD YYYY HH24:MI');
	else
		final_label := coalesce(nullif(pg_catalog.btrim(p_label), ''), 'Data')
			|| ' — ' || pg_catalog.to_char(pg_catalog.now(), 'Mon DD YYYY HH24:MI');
	end if;

	insert into public.community_database_backups (
		label, snapshot, backup_kind, change_summary, previous_backup_id, differences, size_bytes, created_by
	)
	values (
		final_label,
		snapshot_data,
		case when p_backup_kind in ('important', 'manual') then p_backup_kind else 'periodic' end,
		coalesce(nullif(pg_catalog.btrim(p_change_summary), ''), ''),
		previous_backup_id,
		difference_data,
		pg_catalog.octet_length(pg_catalog.convert_to(snapshot_data::text, 'UTF8')),
		auth.uid()
	)
	returning id into backup_id;

	delete from public.community_database_backups
	where id in (
		select id
		from public.community_database_backups
		order by created_at desc
		offset 1440
	);
	return backup_id;
end;
$$;

create or replace function public.restore_community_database_backup(p_backup_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	snapshot_data jsonb;
begin
	if auth.uid() is distinct from 'a6989de4-506a-4bf0-8275-20b4b8669c05'::uuid then
		raise exception 'Only the primary owner can restore backups.' using errcode = '42501';
	end if;
	select snapshot into snapshot_data
	from public.community_database_backups
	where id = p_backup_id;
	if snapshot_data is null then
		raise exception 'The selected backup is unavailable.' using errcode = 'P0002';
	end if;

	delete from public.community_poll_votes;
	delete from public.community_poll_options;
	delete from public.community_polls;
	delete from public.community_event_participants;
	delete from public.community_story_moments;
	delete from public.community_profiles;
	delete from public.moderation_cases;
	delete from public.community_story_episodes;
	delete from public.community_story_settings;
	delete from public.community_announcements;
	delete from public.community_events;
	delete from public.community_players;

	insert into public.community_players select * from pg_catalog.jsonb_populate_recordset(null::public.community_players, snapshot_data->'community_players');
	insert into public.moderation_cases select * from pg_catalog.jsonb_populate_recordset(null::public.moderation_cases, snapshot_data->'moderation_cases');
	insert into public.community_announcements select * from pg_catalog.jsonb_populate_recordset(null::public.community_announcements, snapshot_data->'community_announcements');
	insert into public.community_story_settings select * from pg_catalog.jsonb_populate_recordset(null::public.community_story_settings, snapshot_data->'community_story_settings');
	insert into public.community_story_episodes select * from pg_catalog.jsonb_populate_recordset(null::public.community_story_episodes, snapshot_data->'community_story_episodes');
	insert into public.community_events select * from pg_catalog.jsonb_populate_recordset(null::public.community_events, snapshot_data->'community_events');
	insert into public.community_story_moments select * from pg_catalog.jsonb_populate_recordset(null::public.community_story_moments, snapshot_data->'community_story_moments');
	insert into public.community_event_participants select * from pg_catalog.jsonb_populate_recordset(null::public.community_event_participants, snapshot_data->'community_event_participants');
	insert into public.community_polls select * from pg_catalog.jsonb_populate_recordset(null::public.community_polls, snapshot_data->'community_polls');
	insert into public.community_poll_options select * from pg_catalog.jsonb_populate_recordset(null::public.community_poll_options, snapshot_data->'community_poll_options');
	insert into public.community_poll_votes select * from pg_catalog.jsonb_populate_recordset(null::public.community_poll_votes, snapshot_data->'community_poll_votes');
	insert into public.community_profiles select * from pg_catalog.jsonb_populate_recordset(null::public.community_profiles, snapshot_data->'community_profiles');
end;
$$;

revoke all on function public.create_community_database_backup(text, text, text) from public, anon;
revoke all on function public.restore_community_database_backup(uuid) from public, anon;
grant execute on function public.create_community_database_backup(text, text, text) to authenticated;
grant execute on function public.restore_community_database_backup(uuid) to authenticated;

create or replace function public.staff_role_rank(p_role text)
returns integer
language sql
immutable
set search_path = ''
as $$
	select case p_role
		when 'owner' then 100
		when 'administrator' then 80
		when 'moderator' then 60
		when 'event_manager' then 40
		when 'announcement_manager' then 40
		else 0
	end;
$$;

revoke all on function public.staff_role_rank(text) from public, anon, authenticated;
grant execute on function public.staff_role_rank(text) to authenticated;

create or replace function public.assign_staff_role(p_user_id uuid, p_role text, p_display_name text default '')
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	actor_rank integer;
	target_rank integer;
begin
	if auth.uid() is null then
		raise exception 'Only authorized staff can assign staff roles.' using errcode = '42501';
	end if;
	if p_user_id is null or p_role is null or p_role not in ('owner', 'administrator', 'moderator', 'event_manager', 'announcement_manager') then
		raise exception 'Invalid staff role assignment.' using errcode = '22023';
	end if;
	select coalesce(pg_catalog.max(public.staff_role_rank(role)), 0)
	into actor_rank
	from public.staff_roles
	where user_id = auth.uid();
	target_rank := public.staff_role_rank(p_role);
	if actor_rank <= 0 or target_rank > actor_rank then
		raise exception 'You cannot assign a role higher than your own.' using errcode = '42501';
	end if;
	if p_user_id = auth.uid() and p_user_id::text <> 'a6989de4-506a-4bf0-8275-20b4b8669c05' then
		raise exception 'You cannot change your own staff role.' using errcode = '42501';
	end if;
	if p_user_id::text = 'a6989de4-506a-4bf0-8275-20b4b8669c05' and auth.uid() <> p_user_id then
		raise exception 'Only the primary owner can change this role.' using errcode = '42501';
	end if;

	insert into public.staff_roles (user_id, role, assigned_by, display_name)
	values (p_user_id, p_role, auth.uid(), coalesce(nullif(pg_catalog.btrim(p_display_name), ''), ''))
	on conflict (user_id, role) do update
	set assigned_by = excluded.assigned_by,
		assigned_at = pg_catalog.now(),
		display_name = coalesce(
			nullif(pg_catalog.btrim(p_display_name), ''),
			public.staff_roles.display_name
		);
end;
$$;

create or replace function public.revoke_staff_role(p_user_id uuid, p_role text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	actor_rank integer;
	target_rank integer;
begin
	if auth.uid() is null then
		raise exception 'Only authorized staff can revoke staff roles.' using errcode = '42501';
	end if;
	if p_user_id is null or p_role is null or p_role not in ('owner', 'administrator', 'moderator', 'event_manager', 'announcement_manager') then
		raise exception 'Invalid staff role assignment.' using errcode = '22023';
	end if;
	select coalesce(pg_catalog.max(public.staff_role_rank(role)), 0)
	into actor_rank
	from public.staff_roles
	where user_id = auth.uid();
	target_rank := public.staff_role_rank(p_role);
	if actor_rank <= 0 or target_rank > actor_rank then
		raise exception 'You cannot revoke a role higher than your own.' using errcode = '42501';
	end if;
	if p_user_id = auth.uid() and p_user_id::text <> 'a6989de4-506a-4bf0-8275-20b4b8669c05' then
		raise exception 'You cannot change your own staff role.' using errcode = '42501';
	end if;
	if p_user_id::text = 'a6989de4-506a-4bf0-8275-20b4b8669c05' and auth.uid() <> p_user_id then
		raise exception 'Only the primary owner can change this role.' using errcode = '42501';
	end if;
	lock table public.staff_roles in share row exclusive mode;
	if p_role = 'owner' and (
		select pg_catalog.count(*) from public.staff_roles where role = 'owner'
	) <= 1 then
		raise exception 'The last Owner role cannot be revoked.' using errcode = '23514';
	end if;

	delete from public.staff_roles where user_id = p_user_id and role = p_role;
end;
$$;

create or replace function public.change_staff_role(p_user_id uuid, p_old_role text, p_new_role text, p_display_name text default '')
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	actor_rank integer;
	old_rank integer;
	new_rank integer;
begin
	if auth.uid() is null then
		raise exception 'Only authorized staff can change staff roles.' using errcode = '42501';
	end if;
	if p_user_id is null
		or p_old_role is null
		or p_new_role is null
		or p_old_role not in ('owner', 'administrator', 'moderator', 'event_manager', 'announcement_manager')
		or p_new_role not in ('owner', 'administrator', 'moderator', 'event_manager', 'announcement_manager')
		or p_old_role = p_new_role then
		raise exception 'Choose a different valid staff role.' using errcode = '22023';
	end if;

	lock table public.staff_roles in share row exclusive mode;
		select coalesce(pg_catalog.max(public.staff_role_rank(role)), 0)
		into actor_rank
		from public.staff_roles
		where user_id = auth.uid();
		old_rank := public.staff_role_rank(p_old_role);
		new_rank := public.staff_role_rank(p_new_role);
		if actor_rank <= 0 or old_rank > actor_rank or new_rank > actor_rank then
			raise exception 'You cannot change to or from a role higher than your own.' using errcode = '42501';
		end if;
		if p_user_id = auth.uid() and p_user_id::text <> 'a6989de4-506a-4bf0-8275-20b4b8669c05' then
			raise exception 'You cannot change your own staff role.' using errcode = '42501';
		end if;
		if p_user_id::text = 'a6989de4-506a-4bf0-8275-20b4b8669c05' and auth.uid() <> p_user_id then
			raise exception 'Only the primary owner can change this role.' using errcode = '42501';
	end if;
	if not exists (
		select 1 from public.staff_roles where user_id = p_user_id and role = p_old_role
	) then
		raise exception 'The selected role is no longer assigned to this user.' using errcode = 'P0002';
	end if;
	if p_old_role = 'owner' and (
		select pg_catalog.count(*) from public.staff_roles where role = 'owner'
	) <= 1 then
		raise exception 'The last Owner role cannot be changed.' using errcode = '23514';
	end if;

	insert into public.staff_roles (user_id, role, assigned_by, display_name)
	values (p_user_id, p_new_role, auth.uid(), coalesce(nullif(pg_catalog.btrim(p_display_name), ''), ''))
	on conflict (user_id, role) do update
	set assigned_by = excluded.assigned_by,
		assigned_at = pg_catalog.now();

	delete from public.staff_roles where user_id = p_user_id and role = p_old_role;
end;
$$;

create or replace function public.update_community_event_participant_count()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
	if tg_op = 'INSERT' then
		update public.community_events
		set participant_count = participant_count + 1,
			updated_at = pg_catalog.now()
		where id = new.event_id;
		return new;
	end if;

	update public.community_events
	set participant_count = case when participant_count > 0 then participant_count - 1 else 0 end,
		updated_at = pg_catalog.now()
	where id = old.event_id;
	return old;
end;
$$;

revoke all on function public.update_community_event_participant_count() from public, anon, authenticated;
drop trigger if exists update_event_participant_count on public.community_event_participants;
create trigger update_event_participant_count
	after insert or delete on public.community_event_participants
	for each row execute function public.update_community_event_participant_count();

create or replace function public.add_community_event_participant(p_event_id uuid, p_minecraft_name text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	event_capacity integer;
	event_participant_count integer;
	event_registration_open boolean;
	normalized_name text := pg_catalog.btrim(p_minecraft_name);
begin
	if auth.uid() is null or not public.has_staff_role(array['owner', 'administrator', 'event_manager']) then
		raise exception 'Only event staff can manage participants.' using errcode = '42501';
	end if;
	if p_event_id is null or normalized_name is null or normalized_name = '' then
		raise exception 'Choose an event and enter a Minecraft username.' using errcode = '22023';
	end if;

	select capacity, participant_count, registration_open
	into event_capacity, event_participant_count, event_registration_open
	from public.community_events
	where id = p_event_id
	for update;
	if not found then
		raise exception 'The selected event does not exist.' using errcode = 'P0002';
	end if;
	if not event_registration_open then
		raise exception 'Staff registration is closed for this event.' using errcode = '23514';
	end if;
	if event_capacity is not null and event_participant_count >= event_capacity then
		raise exception 'This event has reached capacity.' using errcode = '23514';
	end if;
	if exists (
		select 1
		from public.community_event_participants
		where event_id = p_event_id and pg_catalog.lower(minecraft_name) = pg_catalog.lower(normalized_name)
	) then
		raise exception 'That player is already listed for this event.' using errcode = '23505';
	end if;

	insert into public.community_event_participants (event_id, minecraft_name, added_by)
	values (p_event_id, normalized_name, auth.uid());
end;
$$;

revoke all on function public.assign_staff_role(uuid, text, text) from public;
revoke all on function public.revoke_staff_role(uuid, text) from public;
revoke all on function public.change_staff_role(uuid, text, text, text) from public;
revoke all on function public.add_community_event_participant(uuid, text) from public;
grant execute on function public.assign_staff_role(uuid, text, text) to authenticated;
grant execute on function public.revoke_staff_role(uuid, text) to authenticated;
grant execute on function public.change_staff_role(uuid, text, text, text) to authenticated;
grant execute on function public.add_community_event_participant(uuid, text) to authenticated;

do $$
begin
	create extension if not exists pg_cron;
exception
	when insufficient_privilege then
		raise notice 'pg_cron is unavailable; create the scheduled backup job in the Supabase Dashboard.';
end;
$$;

do $$
declare
	existing_job_id bigint;
begin
	for existing_job_id in
		execute $query$
			select jobid
			from cron.job
			where jobname = 'east-smp-database-snapshot'
		$query$
	loop
		execute 'select cron.unschedule($1)' using existing_job_id;
	end loop;
	execute $cron$select cron.schedule(
		'east-smp-database-snapshot',
		'*/10 * * * *',
		'select public.create_community_database_backup(''Automatic 10-minute database backup'')'
	)$cron$;
exception
	when undefined_table then
		raise notice 'pg_cron is unavailable; create the scheduled backup job in the Supabase Dashboard.';
	when undefined_function then
		raise notice 'pg_cron scheduling functions are unavailable; create the scheduled backup job in the Supabase Dashboard.';
	when insufficient_privilege then
		raise notice 'pg_cron privileges are unavailable; create the scheduled backup job in the Supabase Dashboard.';
end;
$$;

create or replace function public.write_admin_audit_log()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
	old_row jsonb;
	new_row jsonb;
	row_key text;
	change_text text;
begin
	if tg_op in ('UPDATE', 'DELETE') then
		old_row := pg_catalog.to_jsonb(old);
	end if;
	if tg_op in ('INSERT', 'UPDATE') then
		new_row := pg_catalog.to_jsonb(new);
	end if;

	row_key := coalesce(
		new_row ->> 'id', old_row ->> 'id',
		new_row ->> 'user_id', old_row ->> 'user_id',
		new_row ->> 'player_id', old_row ->> 'player_id'
	);

	insert into public.admin_audit_logs (actor_id, table_name, operation, record_key, old_data, new_data)
	values (auth.uid(), tg_table_name, tg_op, row_key, old_row, new_row);

	change_text := case tg_table_name
		when 'community_players' then 'Player'
		when 'moderation_cases' then 'Warning or ban'
		when 'community_announcements' then 'Announcement'
		when 'community_story_settings' then 'Story settings'
		when 'community_story_episodes' then 'Story episode'
		when 'community_story_moments' then 'Story moment'
		when 'community_events' then 'Event'
		when 'community_event_participants' then 'Event participant'
		when 'community_polls' then 'Poll'
		when 'community_poll_options' then 'Poll option'
		when 'community_profiles' then 'Player profile'
		when 'staff_roles' then 'Staff role'
		else replace(initcap(tg_table_name), '_', ' ')
	end
	|| ' — '
	|| case tg_op
		when 'INSERT' then 'Added'
		when 'UPDATE' then 'Changed'
		when 'DELETE' then 'Deleted'
	end;

	perform public.create_community_database_backup(
		change_text,
		'important',
		change_text
	);

	if tg_op = 'DELETE' then
		return old;
	end if;
	return new;
end;
$$;

revoke all on function public.write_admin_audit_log() from public, anon, authenticated;

do $$
declare
	table_name text;
begin
	foreach table_name in array array[
		'staff_roles', 'community_players', 'moderation_cases',
		'community_announcements', 'community_events', 'community_event_participants', 'community_polls',
		'community_poll_options', 'community_profiles',
		'community_story_settings', 'community_story_episodes', 'community_story_moments'
	]
	loop
		execute pg_catalog.format('drop trigger if exists audit_admin_changes on public.%I', table_name);
		execute pg_catalog.format(
			'create trigger audit_admin_changes after insert or update or delete on public.%I for each row execute function public.write_admin_audit_log()',
			table_name
		);
	end loop;
	drop trigger if exists audit_admin_changes on public.community_database_backups;
end;
$$;

create or replace function public.get_community_polls()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
	select coalesce(
		pg_catalog.jsonb_agg(
			pg_catalog.jsonb_build_object(
				'id', poll.id,
				'title', poll.title,
				'description', poll.description,
				'options', (
					select coalesce(
						pg_catalog.jsonb_agg(
							pg_catalog.jsonb_build_object(
								'id', poll_option.id,
								'label', poll_option.label,
								'votes', (
									select pg_catalog.count(*)
									from public.community_poll_votes poll_vote
									where poll_vote.poll_id = poll.id and poll_vote.option_id = poll_option.id
								)
							) order by poll_option.sort_order
						),
						'[]'::jsonb
					)
					from public.community_poll_options poll_option
					where poll_option.poll_id = poll.id
				)
			) order by poll.created_at desc
		),
		'[]'::jsonb
	)
	from public.community_polls poll
	where poll.is_open;
$$;

create or replace function public.cast_community_poll_vote(p_poll_id uuid, p_voter_id uuid, p_option_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
	if p_poll_id is null or p_voter_id is null or p_option_id is null then
		raise exception 'A poll, voter, and option are required.' using errcode = '22023';
	end if;

	if not exists (
		select 1
		from public.community_polls poll
		join public.community_poll_options poll_option on poll_option.poll_id = poll.id
		where poll.id = p_poll_id and poll.is_open and poll_option.id = p_option_id
	) then
		raise exception 'This poll is closed or the option is invalid.' using errcode = '22023';
	end if;

	insert into public.community_poll_votes (poll_id, voter_id, option_id)
	values (p_poll_id, p_voter_id, p_option_id)
	on conflict (poll_id, voter_id) do update
	set option_id = excluded.option_id,
		created_at = pg_catalog.now();

	return public.get_community_polls();
end;
$$;

revoke all on function public.get_community_polls() from public;
revoke all on function public.cast_community_poll_vote(uuid, uuid, uuid) from public;
grant execute on function public.get_community_polls() to anon, authenticated;
grant execute on function public.cast_community_poll_vote(uuid, uuid, uuid) to anon, authenticated;
