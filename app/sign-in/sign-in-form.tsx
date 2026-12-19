'use client';
import {use, useActionState} from 'react';
import {Alert, AlertDescription, AlertTitle} from '@/components/quartz/ui/alert';
import {Button} from '@/components/quartz/ui/button';
import {Field, FieldError, FieldLabel, Form, FormActions, FormStatus} from '@/components/quartz/ui/field';
import {Input} from '@/components/quartz/ui/input';
import {sendLink, signInWithProvider, type LinkState} from './actions';

const LINK_ERRORS: Record<string, string> = {
  link: 'That sign-in link is not valid any more. Links work once, for one hour. Ask for a new one.',
  google: 'Google sign-in could not start. Try again, or use the email link.',
  claude: 'Claude sign-in could not start. Try again, or use the email link.',
  denied: 'The sign-in did not finish. Try again, or use another way to sign in.',
};

export function SignInForm({searchParams}: {searchParams: Promise<{next?: string; error?: string}>}) {
  const {next = '/', error} = use(searchParams);
  const [state, action, pending] = useActionState<LinkState, FormData>(sendLink, {});

  return (
    <div className="flex flex-col gap-6">
      {error && LINK_ERRORS[error] && (
        <Alert status="fail">
          <AlertTitle>Sign-in failed</AlertTitle>
          <AlertDescription>{LINK_ERRORS[error]}</AlertDescription>
        </Alert>
      )}
      <Form action={action} pending={pending} errors={state.error ? {email: state.error} : undefined}>
        <input type="hidden" name="next" value={next} />
        <Field name="email">
          <FieldLabel>Email</FieldLabel>
          <Input type="email" name="email" autoComplete="email" placeholder="you@example.com" required />
          <FieldError />
        </Field>
        <FormActions>
          <Button type="submit" pending={pending} pendingLabel="Sending">Email me a sign-in link</Button>
        </FormActions>
        <FormStatus>{state.sentTo ? `Check ${state.sentTo} for a link. It works once, for one hour.` : null}</FormStatus>
      </Form>
      <form action={signInWithProvider} className="flex flex-wrap gap-2">
        <input type="hidden" name="next" value={next} />
        <Button type="submit" name="provider" value="google" variant="secondary">Continue with Google</Button>
        <Button type="submit" name="provider" value="claude" variant="secondary">Continue with Claude</Button>
      </form>
    </div>
  );
}
