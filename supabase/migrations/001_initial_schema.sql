-- FinWise MVP schema. All monetary values are integer satang.
create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '', currency text not null default 'THB' check(currency='THB'),
  monthly_income_cents bigint not null default 0 check(monthly_income_cents >= 0),
  fixed_expenses_cents bigint not null default 0 check(fixed_expenses_cents >= 0),
  current_savings_cents bigint not null default 0 check(current_savings_cents >= 0),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.categories (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check(length(trim(name)) between 1 and 40), kind text not null check(kind in ('income','expense','both')),
  color text not null default '#168C83', is_default boolean not null default false, created_at timestamptz not null default now(),
  unique(user_id,name,kind)
);
create table public.transactions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  category_id uuid not null references public.categories(id) on delete restrict,
  type text not null check(type in ('income','expense')), amount_cents bigint not null check(amount_cents > 0),
  description text not null default '' check(length(description) <= 160), transaction_date date not null,
  recurring_rule_id uuid, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index transactions_user_date_idx on public.transactions(user_id,transaction_date desc);
create index transactions_user_category_idx on public.transactions(user_id,category_id,transaction_date desc);
create table public.budgets (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  month date not null check(extract(day from month)=1), total_cents bigint not null check(total_cents >= 0), created_at timestamptz not null default now(), unique(user_id,month)
);
create table public.budget_categories (
  id uuid primary key default gen_random_uuid(), budget_id uuid not null references public.budgets(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, category_id uuid not null references public.categories(id) on delete cascade,
  amount_cents bigint not null check(amount_cents >= 0), unique(budget_id,category_id)
);
create table public.financial_goals (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check(length(trim(name)) between 1 and 80), target_cents bigint not null check(target_cents > 0),
  initial_cents bigint not null default 0 check(initial_cents >= 0), target_date date not null, created_at timestamptz not null default now()
);
create table public.goal_contributions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  goal_id uuid not null references public.financial_goals(id) on delete cascade, amount_cents bigint not null check(amount_cents > 0),
  contribution_date date not null default current_date, note text not null default '' check(length(note)<=120), created_at timestamptz not null default now()
);
create table public.ai_conversations (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'บทสนทนาใหม่', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.ai_messages (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  role text not null check(role in ('user','assistant')), content text not null check(length(content)<=4000), created_at timestamptz not null default now()
);
create table public.ai_rate_limits (
  user_id uuid primary key references auth.users(id) on delete cascade, window_started_at timestamptz not null default now(), request_count integer not null default 0 check(request_count>=0)
);
create table public.recurring_rules (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  category_id uuid not null references public.categories(id) on delete restrict, type text not null check(type in ('income','expense')),
  amount_cents bigint not null check(amount_cents>0), description text not null default '' check(length(description)<=160),
  frequency text not null check(frequency in ('weekly','monthly')), next_date date not null, active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.transactions add constraint transactions_recurring_rule_fk foreign key(recurring_rule_id) references public.recurring_rules(id) on delete set null;
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  action text not null, entity text not null, entity_id uuid, created_at timestamptz not null default now()
);

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin
  insert into public.profiles(id,full_name) values(new.id,coalesce(new.raw_user_meta_data->>'full_name','')) on conflict(id) do nothing;
  insert into public.categories(user_id,name,kind,is_default) values
    (new.id,'เงินเดือน','income',true),(new.id,'รายได้อื่น','income',true),
    (new.id,'อาหาร','expense',true),(new.id,'การเดินทาง','expense',true),(new.id,'ที่อยู่อาศัย','expense',true),
    (new.id,'การศึกษา','expense',true),(new.id,'สุขภาพ','expense',true),(new.id,'ความบันเทิง','expense',true),
    (new.id,'หนี้สิน','expense',true),(new.id,'การออม','expense',true),(new.id,'อื่น ๆ','expense',true);
  return new;
end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.budgets enable row level security;
alter table public.budget_categories enable row level security;
alter table public.financial_goals enable row level security;
alter table public.goal_contributions enable row level security;
alter table public.ai_conversations enable row level security;
alter table public.ai_messages enable row level security;
alter table public.ai_rate_limits enable row level security;
alter table public.recurring_rules enable row level security;
alter table public.audit_logs enable row level security;

create policy "own profile" on public.profiles for all using(id=auth.uid()) with check(id=auth.uid());
create policy "own categories" on public.categories for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own transactions" on public.transactions for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own budgets" on public.budgets for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own budget categories" on public.budget_categories for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own goals" on public.financial_goals for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own goal contributions" on public.goal_contributions for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own conversations" on public.ai_conversations for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own messages" on public.ai_messages for all using(user_id=auth.uid()) with check(user_id=auth.uid());
-- No direct policies on ai_rate_limits: only the atomic security-definer RPC below can access it.
create policy "own recurring rules" on public.recurring_rules for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "own audit logs" on public.audit_logs for select using(user_id=auth.uid());
drop policy if exists "insert own audit logs" on public.audit_logs;

-- Reject references across account boundaries even when a caller writes through the public API.
create or replace function public.check_category_owner() returns trigger language plpgsql security invoker set search_path=public as $$
begin
  if not exists(select 1 from public.categories c where c.id=new.category_id and c.user_id=new.user_id) then
    raise exception 'category does not belong to user';
  end if;
  return new;
end; $$;
create trigger transaction_category_owner before insert or update of category_id,user_id on public.transactions for each row execute function public.check_category_owner();
create trigger budget_category_owner before insert or update of category_id,user_id on public.budget_categories for each row execute function public.check_category_owner();
create trigger recurring_category_owner before insert or update of category_id,user_id on public.recurring_rules for each row execute function public.check_category_owner();
create or replace function public.check_budget_owner() returns trigger language plpgsql security invoker set search_path=public as $$
begin if not exists(select 1 from public.budgets b where b.id=new.budget_id and b.user_id=new.user_id) then raise exception 'budget does not belong to user'; end if; return new; end; $$;
create trigger budget_parent_owner before insert or update of budget_id,user_id on public.budget_categories for each row execute function public.check_budget_owner();
create or replace function public.check_goal_owner() returns trigger language plpgsql security invoker set search_path=public as $$
begin if not exists(select 1 from public.financial_goals g where g.id=new.goal_id and g.user_id=new.user_id) then raise exception 'goal does not belong to user'; end if; return new; end; $$;
create trigger goal_parent_owner before insert or update of goal_id,user_id on public.goal_contributions for each row execute function public.check_goal_owner();
create or replace function public.check_conversation_owner() returns trigger language plpgsql security invoker set search_path=public as $$
begin if not exists(select 1 from public.ai_conversations c where c.id=new.conversation_id and c.user_id=new.user_id) then raise exception 'conversation does not belong to user'; end if; return new; end; $$;
create trigger message_parent_owner before insert or update of conversation_id,user_id on public.ai_messages for each row execute function public.check_conversation_owner();

-- Claim and advance a due recurring rule atomically to avoid duplicate monthly entries.
create or replace function public.record_recurring_rule(p_rule_id uuid) returns uuid language plpgsql security invoker set search_path=public as $$
declare r public.recurring_rules%rowtype; new_id uuid;
begin
  select * into r from public.recurring_rules where id=p_rule_id and user_id=auth.uid() and active for update;
  if not found then raise exception 'recurring rule not found'; end if;
  if r.next_date > current_date then raise exception 'recurring rule is not due'; end if;
  insert into public.transactions(user_id,category_id,type,amount_cents,description,transaction_date,recurring_rule_id)
  values(r.user_id,r.category_id,r.type,r.amount_cents,r.description,r.next_date,r.id) returning id into new_id;
  update public.recurring_rules set next_date=case when r.frequency='weekly' then r.next_date+7 else (r.next_date+interval '1 month')::date end where id=r.id;
  return new_id;
end; $$;
grant execute on function public.record_recurring_rule(uuid) to authenticated;

create or replace function public.consume_ai_rate_limit() returns boolean language plpgsql security definer set search_path=public,pg_temp as $$
declare actor uuid:=auth.uid(); attempts integer;
begin
  if actor is null then return false; end if;
  insert into public.ai_rate_limits as rate(user_id,window_started_at,request_count) values(actor,now(),1)
  on conflict(user_id) do update set
    window_started_at=case when rate.window_started_at < now()-interval '1 minute' then now() else rate.window_started_at end,
    request_count=case when rate.window_started_at < now()-interval '1 minute' then 1 else rate.request_count+1 end
  returning request_count into attempts;
  return attempts<=10;
end; $$;
grant execute on function public.consume_ai_rate_limit() to authenticated;

-- Keep an immutable, metadata-only history for important financial changes.
create or replace function public.audit_financial_change() returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
declare row_data jsonb; owner_id uuid; item_id uuid;
begin
  row_data:=case when tg_op='DELETE' then to_jsonb(old) else to_jsonb(new) end;
  owner_id:=coalesce((row_data->>'user_id')::uuid,(row_data->>'id')::uuid);
  item_id:=(row_data->>'id')::uuid;
  insert into public.audit_logs(user_id,action,entity,entity_id) values(owner_id,lower(tg_op),tg_table_name,item_id);
  if tg_op='DELETE' then return old; else return new; end if;
end; $$;
create trigger audit_profile after insert or update on public.profiles for each row execute function public.audit_financial_change();
create trigger audit_transaction after insert or update or delete on public.transactions for each row execute function public.audit_financial_change();
create trigger audit_budget after insert or update or delete on public.budgets for each row execute function public.audit_financial_change();
create trigger audit_budget_category after insert or update or delete on public.budget_categories for each row execute function public.audit_financial_change();
create trigger audit_goal after insert or update or delete on public.financial_goals for each row execute function public.audit_financial_change();
create trigger audit_goal_contribution after insert or update or delete on public.goal_contributions for each row execute function public.audit_financial_change();
create trigger audit_recurring_rule after insert or update or delete on public.recurring_rules for each row execute function public.audit_financial_change();
