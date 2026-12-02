import { NextResponse } from 'next/server'
import { userClient } from '@/lib/server-auth'
import { transactionSchema } from '@/lib/validation'
export async function POST(req:Request) {
 const auth=await userClient(); if(!auth) return NextResponse.json({error:'กรุณาเข้าสู่ระบบ'},{status:401})
 const parsed=transactionSchema.safeParse(await req.json().catch(()=>null)); if(!parsed.success) return NextResponse.json({error:'ข้อมูลรายการไม่ถูกต้อง'},{status:400})
 const {data:category}=await auth.db.from('categories').select('id').eq('id',parsed.data.category_id).eq('user_id',auth.user.id).maybeSingle()
 if(!category) return NextResponse.json({error:'ไม่พบหมวดหมู่ของบัญชีนี้'},{status:400})
 const {data,error}=await auth.db.from('transactions').insert({...parsed.data,user_id:auth.user.id}).select().single()
 if(error) return NextResponse.json({error:'บันทึกรายการไม่สำเร็จ'},{status:400})
 return NextResponse.json({data},{status:201})
}
