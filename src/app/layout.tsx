import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'FinWise — เข้าใจการเงิน วางแผนได้มั่นใจ',
  description: 'จัดการรายรับรายจ่าย วางงบประมาณ และติดตามเป้าหมายการเงินส่วนบุคคล',
}

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="th"><body>{children}</body></html>
}
