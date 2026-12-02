import { createClient } from '@supabase/supabase-js'
import { headers } from 'next/headers'
export async function userClient() {
  const auth=(await headers()).get('authorization')
  const token=auth?.startsWith('Bearer ')?auth.slice(7):''
  if(!token) return null
  const url=process.env.NEXT_PUBLIC_SUPABASE_URL, key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
  if(!url||!key) return null
  const db=createClient(url,key,{global:{headers:{Authorization:`Bearer ${token}`}},auth:{persistSession:false,autoRefreshToken:false}})
  const {data,error}=await db.auth.getUser(token)
  if(error||!data.user) return null
  return {db,user:data.user}
}
