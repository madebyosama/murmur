import type {Metadata} from 'next';
import '@/components/quartz/styles.css';
import '@/styles/murmur-theme.css';
import {QuartzPortalProvider} from '@/lib/quartz/portal';
import {Toaster} from '@/components/quartz/ui/toast';
import {themeScript} from '@/components/murmur/theme-script';

export const metadata: Metadata = {
  title: 'Murmur',
  description: 'The posts that matter, ranked.',
};

export default function RootLayout({children}: LayoutProps<'/'>) {
  return (
    // suppressHydrationWarning: themeScript sets data-theme before React hydrates.
    <html lang="en" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{__html: themeScript}} />
      </head>
      <body className="quartz">
        <QuartzPortalProvider>
          {children}
          <Toaster />
        </QuartzPortalProvider>
      </body>
    </html>
  );
}
