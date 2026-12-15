import type {Metadata} from 'next';
import '@/components/quartz/styles.css';
import '@/styles/murmur-theme.css';
import {QuartzPortalProvider} from '@/lib/quartz/portal';
import {Toaster} from '@/components/quartz/ui/toast';

export const metadata: Metadata = {
  title: 'Murmur',
  description: 'The posts that matter, ranked.',
};

export default function RootLayout({children}: LayoutProps<'/'>) {
  return (
    <html lang="en">
      <body className="quartz">
        <QuartzPortalProvider>
          {children}
          <Toaster />
        </QuartzPortalProvider>
      </body>
    </html>
  );
}
