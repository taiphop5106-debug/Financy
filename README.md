# FinWise MVP

FinWise is a Thai personal finance MVP built with Next.js App Router, TypeScript, Tailwind CSS, Supabase Auth/PostgreSQL, Zod and Recharts. Monetary values are stored as integer satang. The app does not seed or display mock balances.

## Architecture and user flow

- The browser uses Supabase Auth and reads only the signed-in user's rows. PostgreSQL RLS applies `auth.uid()` ownership policies to each private table.
- Mutations that accept financial transaction input go through Next.js route handlers. The handlers validate payloads with Zod, validate the bearer token, and then use the user's JWT for database access so RLS remains active.
- Financial calculations are pure functions in `src/lib/finance.ts` and run on integer satang.
- Flow: register/sign in → complete profile → dashboard → transactions, monthly budget and goals → optional AI assistant → sign out and return to the same Supabase account.
- The AI route queries only the authenticated user's financial rows, calculates monthly totals and six-month trends on the backend, and gives the model those derived facts. It never accepts financial figures supplied by the browser as trusted facts. AI is disabled with an explicit message until configured.

## Run locally

1. Install Node.js 20.9+ and run `npm install`.
2. Create a Supabase project on its free plan and copy `.env.example` to `.env.local`.
3. Fill in `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` using the project's public URL and anon/publishable key. Never put a service-role key in a `NEXT_PUBLIC_*` variable.
4. In Supabase SQL Editor, run `supabase/migrations/001_initial_schema.sql` from this repository. It installs FinWise tables, signup profile/category defaults, indexes, constraints, and RLS.
5. In Supabase Auth settings, configure the local site URL (`http://localhost:3000`) and email confirmation/redirect settings as desired.
6. Start with `npm run dev`. Without Supabase environment values the app displays setup instructions rather than fake data.

## Optional AI

The assistant works only through `/api/assistant`. Set `OPENAI_API_KEY`, and optionally `OPENAI_BASE_URL` and `OPENAI_MODEL`, in the server environment. These values are never exposed to the browser. The default model endpoint may incur provider charges; leave it unset to keep the app's AI feature disabled. The backend enforces Zod payload validation and an atomic per-user 10-request/minute database limit. Do not enable the AI feature until you have reviewed provider privacy, retention and pricing terms.

## Available features

- Supabase email/password signup, login, session persistence and logout.
- Personal profile with THB monthly income, fixed expenses and savings balance.
- Add, edit and delete income/expense transactions; category and month filters; user-owned custom expense categories.
- Dashboard totals, category breakdown and six-month income/expense chart calculated from stored transaction rows.
- Monthly total/category budgets with actual spend and 80%/100% status indicators.
- Multiple goals, contributions, saved percentage, amount remaining and required monthly saving estimate.
- Weekly/monthly recurring rules with atomic, due-only transaction recording.
- Thai/English AI chat responses when configured; conversation/message records are private to the owner.

## Verification

Run `npm test`, `npm run lint`, and `npm run build`. Supabase integration and RLS behavior require a configured Supabase project; the repository does not contain credentials and the UI does not pretend those checks have run.

## Scope limitations

Recurring rules are manually activated by the user on their due date; there is no paid scheduling worker or background notification service. The AI rate limit is an atomic per-user database guard, not an IP-based distributed abuse-control service. Profile, budget, goal, and delete forms use Supabase's RLS-protected client directly; keep the SQL policies in place and test them against separate users before production. Audit rows currently cover transaction create/update and recording a recurring entry.
