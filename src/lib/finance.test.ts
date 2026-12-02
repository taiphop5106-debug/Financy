import { describe, it } from 'node:test'
import assert from 'node:assert/strict'
import { budgetUtilization, expenseByCategory, goalProgress, netCashFlow, requiredMonthlySavings, savingsRate, totalExpenses, totalIncome } from './finance'

const sample=[{type:'income' as const,amount_cents:2500000,category_id:'salary',transaction_date:'2026-12-01'},{type:'expense' as const,amount_cents:100000,category_id:'food',transaction_date:'2026-12-02'},{type:'expense' as const,amount_cents:35000,category_id:'food',transaction_date:'2026-12-03'},{type:'expense' as const,amount_cents:200000,category_id:'rent',transaction_date:'2026-12-04'}]
describe('financial calculations use integer satang',()=>{
 it('totals income, expenses and net cash flow',()=>{assert.equal(totalIncome(sample),2500000);assert.equal(totalExpenses(sample),335000);assert.equal(netCashFlow(sample),2165000)})
 it('groups expense by category',()=>{assert.deepEqual(expenseByCategory(sample),{food:135000,rent:200000})})
 it('calculates budget utilization and savings rate safely',()=>{assert.equal(budgetUtilization(80000,100000),80);assert.equal(budgetUtilization(10,0),0);assert.equal(savingsRate(sample),86.6);assert.equal(savingsRate([]),0)})
 it('calculates goal progress and rounds required savings up',()=>{assert.equal(goalProgress(250,1000),25);assert.equal(goalProgress(1200,1000),100);assert.equal(requiredMonthlySavings(1000,200,3),267);assert.equal(requiredMonthlySavings(1000,1200,3),0)})
})
