import { NextResponse } from 'next/server'
import { userClient } from '@/lib/server-auth'
import { transactionSchema } from '@/lib/validation'
export async function PUT(req:Request,{params}:{params:Promise<{id:string}>}) {
 const auth=await userClient(); if(!auth)return NextResponse.json({error:'กรุณาเข้าสู่ระบบ'},{status:401})
 const {id}=await params, parsed=transactionSchema.safeParse(await req.json().catch(()=>null)); if(!parsed.success)return NextResponse.json({error:'ข้อมูลรายการไม่ถูกต้อง'},{status:400})
 const {data:category}=await auth.db.from('categories').select('id').eq('id',parsed.data.category_id).eq('user_id',auth.user.id).maybeSingle();if(!category)return NextResponse.json({error:'ไม่พบหมวดหมู่ของบัญชีนี้'},{status:400})
 const {data,error}=await auth.db.from('transactions').update(parsed.data).eq('id',id).eq('user_id',auth.user.id).select('id').maybeSingle()
 if(error||!data)return NextResponse.json({error:'แก้ไขรายการไม่สำเร็จ'},{status:400})
 return NextResponse.json({ok:true})
}
export async function DELETE(_req:Request,{params}:{params:Promise<{id:string}>}) {
 const auth=await userClient();if(!auth)return NextResponse.json({error:'กรุณาเข้าสู่ระบบ'},{status:401})
 const {id}=await params,{data,error}=await auth.db.from('transactions').delete().eq('id',id).eq('user_id',auth.user.id).select('id').maybeSingle()
 if(error||!data)return NextResponse.json({error:'ลบรายการไม่สำเร็จ'},{status:400})
 return NextResponse.json({ok:true})
}
