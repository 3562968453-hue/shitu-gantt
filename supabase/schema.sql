-- 师徒沟通甘特图 · 多人协作（免登录可读写）
-- 在 Supabase Dashboard → SQL Editor 中整段执行

-- 任务主表
create table if not exists public.gantt_tasks (
  id text primary key,
  name text not null,
  start_date text not null default '',
  end_date text not null default '',
  deliver text not null default '',
  status text not null default '待推进',
  sort_order int not null default 0,
  updated_at timestamptz not null default now()
);

-- 任务建议（与任务一对一）
create table if not exists public.gantt_suggestions (
  task_id text primary key references public.gantt_tasks(id) on delete cascade,
  content text not null default '',
  updated_at timestamptz not null default now()
);

-- 自动刷新 updated_at
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_gantt_tasks_updated on public.gantt_tasks;
create trigger trg_gantt_tasks_updated
before update on public.gantt_tasks
for each row execute function public.set_updated_at();

drop trigger if exists trg_gantt_suggestions_updated on public.gantt_suggestions;
create trigger trg_gantt_suggestions_updated
before update on public.gantt_suggestions
for each row execute function public.set_updated_at();

-- 开启 RLS，并允许匿名读写（方案2：点开就能改）
alter table public.gantt_tasks enable row level security;
alter table public.gantt_suggestions enable row level security;

drop policy if exists "public read tasks" on public.gantt_tasks;
drop policy if exists "public insert tasks" on public.gantt_tasks;
drop policy if exists "public update tasks" on public.gantt_tasks;
drop policy if exists "public delete tasks" on public.gantt_tasks;

create policy "public read tasks" on public.gantt_tasks for select using (true);
create policy "public insert tasks" on public.gantt_tasks for insert with check (true);
create policy "public update tasks" on public.gantt_tasks for update using (true) with check (true);
create policy "public delete tasks" on public.gantt_tasks for delete using (true);

drop policy if exists "public read suggestions" on public.gantt_suggestions;
drop policy if exists "public insert suggestions" on public.gantt_suggestions;
drop policy if exists "public update suggestions" on public.gantt_suggestions;
drop policy if exists "public delete suggestions" on public.gantt_suggestions;

create policy "public read suggestions" on public.gantt_suggestions for select using (true);
create policy "public insert suggestions" on public.gantt_suggestions for insert with check (true);
create policy "public update suggestions" on public.gantt_suggestions for update using (true) with check (true);
create policy "public delete suggestions" on public.gantt_suggestions for delete using (true);

-- Realtime：Dashboard → Database → Replication 勾选这两张表
-- 或执行：
alter publication supabase_realtime add table public.gantt_tasks;
alter publication supabase_realtime add table public.gantt_suggestions;

-- 初始 13 项任务（若已有数据可跳过）
insert into public.gantt_tasks (id, name, start_date, end_date, deliver, status, sort_order) values
  ('t1',  '1.复测并闭环 6843 二供 AE & AWB 异常', '2026-08-01', '2026-08-20', '任务进度 · 已完成', '已完成', 1),
  ('t6',  '6.完成 X6843 V1.0 JIRA 单据状态统计', '2026-08-05', '2026-08-25', '阻塞与支持 · 已完成', '已完成', 2),
  ('t2',  '2.补齐一供前摄 4800–6400 清晰度差异澄清', '2026-08-10', '2026-09-15', '任务进度 · 进行中', '进行中', 3),
  ('t7',  '7.明确棕深肤 ISP 差异拍板人和入单策略', '2026-08-27', '2026-09-05', '阻塞与支持 · 待决策', '待决策', 4),
  ('t8',  '8.对关键争议点获取 SE 明确拍板结论', '2026-08-27', '2026-09-10', '阻塞与支持 · 等待支持', '等待支持', 5),
  ('t3',  '3.建立项目外事项清单与固定处理时段', '2026-09-01', '2026-09-30', '偏差复盘 · 待推进', '待推进', 6),
  ('t4',  '4.为客观项和交付件补齐明确截止日期', '2026-09-01', '2026-09-20', '偏差复盘 · 待推进', '待推进', 7),
  ('t5',  '5.评审前1–2天完成结论并同步 fail 风险', '2026-09-01', '2026-10-31', '偏差复盘 · 机制化执行', '待推进', 8),
  ('t9',  '9.辅助设定输出件制定截止日期', '2026-09-01', '2026-09-15', '下月关键 · 待推进', '待推进', 9),
  ('t10', '10.完成 X6843 二供效果判断', '2026-09-01', '2026-09-30', '下月关键 · 待推进', '待推进', 10),
  ('t11', '11.Skill 扩展至读取客观评测其他项', '2026-09-15', '2026-10-15', '下月关键 · 待推进', '待推进', 11),
  ('t12', '12.关键评审前风险预警/提前同步分配', '2026-09-01', '2026-10-31', '下月关键 · 待推进', '待推进', 12),
  ('t13', '13.建立输出件截止日期与风险前置机制', '', '', '行动项 · 待确认 · 负责人韦安瑞', '待确认', 13)
on conflict (id) do nothing;
