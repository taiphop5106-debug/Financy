export type MoneyTransaction = { amount_cents: number; type: 'income' | 'expense'; category_id: string; transaction_date: string }
export function totalIncome(rows: MoneyTransaction[]) { return rows.filter(x => x.type === 'income').reduce((n,x) => n + x.amount_cents, 0) }
export function totalExpenses(rows: MoneyTransaction[]) { return rows.filter(x => x.type === 'expense').reduce((n,x) => n + x.amount_cents, 0) }
export function netCashFlow(rows: MoneyTransaction[]) { return totalIncome(rows) - totalExpenses(rows) }
export function expenseByCategory(rows: MoneyTransaction[]) { return rows.filter(x => x.type === 'expense').reduce<Record<string,number>>((a,x) => (a[x.category_id]=(a[x.category_id]||0)+x.amount_cents,a),{}) }
export function budgetUtilization(spentCents: number, budgetCents: number) { return budgetCents <= 0 ? 0 : spentCents / budgetCents * 100 }
export function savingsRate(rows: MoneyTransaction[]) { const income=totalIncome(rows); return income <= 0 ? 0 : netCashFlow(rows)/income*100 }
export function goalProgress(savedCents:number,targetCents:number) { return targetCents <= 0 ? 0 : Math.min(100,savedCents/targetCents*100) }
export function requiredMonthlySavings(targetCents:number,savedCents:number,months:number) { return months <= 0 ? Math.max(0,targetCents-savedCents) : Math.ceil(Math.max(0,targetCents-savedCents)/months) }
export function thb(cents:number) { return new Intl.NumberFormat('th-TH',{style:'currency',currency:'THB',maximumFractionDigits:2}).format(cents/100) }
