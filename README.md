# 师徒沟通甘特图 · 多人协作版

**别人点开链接就能看；你（或任何人）也能直接改** —— 页面挂在 GitHub Pages，数据存在 Supabase。

> 说明：纯 GitHub 不能免登录写库。本方案用 GitHub 只托管网页，用 Supabase 存任务/建议并实时同步。

---

## 你要完成的 3 步

### ① 创建免费 Supabase 项目

1. 打开 https://supabase.com → 注册/登录 → **New project**
2. 进入项目 → 左侧 **SQL Editor** → New query
3. 把本仓库 `supabase/schema.sql` **整段粘贴执行**
4. 左侧 **Database → Publications / Replication**，确认 `gantt_tasks`、`gantt_suggestions` 已加入 Realtime  
   （SQL 里已尝试 `alter publication`；若报错，在界面勾选即可）
5. **Project Settings → API**，复制：
   - Project URL
   - `anon` `public` key

### ② 填配置

1. 复制 `config.example.js` 为 `config.js`
2. 填入 URL 和 anon key

```js
window.GANTT_CONFIG = {
  supabaseUrl: "https://xxxx.supabase.co",
  supabaseAnonKey: "eyJhbGciOi...",
  editPin: ""   // 留空 = 任何人都能改；填口令则需解锁才可改
};
```

本地预览：用浏览器直接打开 `index.html`（或用 Live Server）。  
看到右上角 **已同步 / 可编辑** 即成功。

### ③ 发布到 GitHub Pages（对方免登录打开）

1. 本机执行：`gh auth login`（或浏览器登录 GitHub）
2. 新建公开仓库，例如 `shitu-gantt`
3. 把本文件夹内容推上去（`index.html`、`config.js`、`config.example.js`、`supabase/`）
4. 仓库 **Settings → Pages → Source：Deploy from branch → main / root**
5. 得到链接类似：`https://你的用户名.github.io/shitu-gantt/`

把链接发给同事即可：**不用登录就能看**；`editPin` 为空时也能直接改。

---

## 功能一览

| 功能 | 说明 |
|------|------|
| 多人同步 | 改日期/建议后，其他人几秒内看到 |
| 扁平行高 | 建议默认一行摘要，点开再展开编辑 |
| 设置弹窗 | 取消 / 保存 / × / Esc |
| 缩放 | Ctrl++/−/0 与右上角按钮 |
| 大图模式 | 👁 开关，Esc 退出 |
| 可选口令 | `editPin` 非空时，查看免登录，编辑需解锁 |

---

## 安全提醒（重要）

`editPin: ""` 时，**任何拿到链接的人都能改数据**。  
适合小团队内部分享。若链接会外传，请设置 `editPin`，或以后再加登录。

`anon` key 本来就会暴露在前端，靠的是 Supabase RLS。当前策略是公开读写，请勿存机密。

---

## 文件结构

```
师徒甘特图-协作版/
  index.html
  config.js              ← 填你的密钥（可提交；anon 本就可公开）
  config.example.js
  supabase/schema.sql
  README.md
```

---

## 需要我继续帮你时

1. 你完成 Supabase 创建并执行 SQL 后，把 **Project URL + anon key** 发我（或自己写入 `config.js`）
2. 你在本机执行 `gh auth login` 后告诉我，我可以帮你 **建仓库并开启 Pages**
