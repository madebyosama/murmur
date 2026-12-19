'use client';
import {use, useActionState} from 'react';
import {Button} from '@/components/quartz/ui/button';
import {Form, FormActions, FormStatus} from '@/components/quartz/ui/field';
import {acceptInvite} from './actions';

export function AcceptForm({params, email}: {params: Promise<{token: string}>; email: string}) {
  const {token} = use(params);
  const [state, action, pending] = useActionState(acceptInvite.bind(null, token), {});
  return (
    <Form action={action} pending={pending}>
      <p className="type-body text-text-2">You&apos;re signed in as {email}. The invite must be for this email.</p>
      <FormActions>
        <Button type="submit" pending={pending} pendingLabel="Joining">Join the workspace</Button>
      </FormActions>
      <FormStatus status={state.error ? 'fail' : undefined}>{state.error}</FormStatus>
    </Form>
  );
}
