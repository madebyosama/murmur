import {AppShell} from '@/components/murmur/app-shell';
import {ThemeSwitch} from '@/components/murmur/theme-switch';
import {PageHeader, PageHeaderContent, PageHeaderDescription, PageHeaderRow, PageHeaderTitle} from '@/components/quartz/ui/page-header';

export default function AppearancePage() {
  return (
    <AppShell crumbs={[{label: 'Settings'}, {label: 'Appearance'}]}>
      <PageHeader>
        <PageHeaderRow>
          <PageHeaderContent>
            <PageHeaderTitle>Appearance</PageHeaderTitle>
            <PageHeaderDescription>System follows your device. Your choice is kept in this browser.</PageHeaderDescription>
          </PageHeaderContent>
        </PageHeaderRow>
      </PageHeader>
      <ThemeSwitch />
    </AppShell>
  );
}
