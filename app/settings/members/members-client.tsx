'use client';
import {useActionState, useTransition} from 'react';
import {Button} from '@/components/quartz/ui/button';
import {Field, FieldDescription, FieldError, FieldLabel, Form, FormActions} from '@/components/quartz/ui/field';
import {Input} from '@/components/quartz/ui/input';
import {NativeSelect, NativeSelectOption} from '@/components/quartz/ui/select';
import {TableRowActions, TableRowActionsItem, TableRowActionsMenu} from '@/components/quartz/ui/table';
import {toast} from '@/components/quartz/ui/toast';
import {invite, removeMember, setRole, type InviteState} from './actions';

export function InviteForm() {
  const [state, action, pending] = useActionState<InviteState, FormData>(invite, {});
  return (
    <Form action={action} pending={pending} errors={state.error ? {email: state.error} : undefined}>
      <Field name="email">
        <FieldLabel>Email</FieldLabel>
        <Input type="email" name="email" autoComplete="off" placeholder="teammate@example.com" required />
        <FieldError />
      </Field>
      <Field name="role">
        <FieldLabel>Role</FieldLabel>
        <NativeSelect name="role" defaultValue="member">
          <NativeSelectOption value="member">Member</NativeSelectOption>
          <NativeSelectOption value="owner">Owner</NativeSelectOption>
        </NativeSelect>
        <FieldDescription>Owners can invite, remove people and change roles.</FieldDescription>
      </Field>
      <FormActions>
        <Button type="submit" pending={pending} pendingLabel="Creating">Create invite link</Button>
      </FormActions>
      {state.link && (
        <Field>
          <FieldLabel>Invite link for {state.email}</FieldLabel>
          <Input mode="copy" value={state.link} copyLabel="Copy invite link" />
          <FieldDescription>Send it to them yourself. It works once, for that email only, for 7 days.</FieldDescription>
        </Field>
      )}
    </Form>
  );
}

// Row menu: owners change roles and remove people; anyone can leave (their own row).
export function MemberActions({userId, email, role, isMe, iAmOwner}: {
  userId: string; email: string; role: string; isMe: boolean; iAmOwner: boolean;
}) {
  const [, start] = useTransition();
  const run = (work: () => Promise<{error?: string}>) => start(async () => {
    const {error} = await work();
    if (error) toast.fail(error);
  });
  if (!isMe && !iAmOwner) return null;
  return (
    <TableRowActions>
      <TableRowActionsMenu label={`Actions for ${email}`}>
        {iAmOwner && (role === 'owner'
          ? <TableRowActionsItem onClick={() => run(() => setRole(userId, 'member'))}>Make member</TableRowActionsItem>
          : <TableRowActionsItem onClick={() => run(() => setRole(userId, 'owner'))}>Make owner</TableRowActionsItem>)}
        {isMe
          ? <TableRowActionsItem variant="destructive" onClick={() => run(() => removeMember(userId))}>Leave workspace</TableRowActionsItem>
          : <TableRowActionsItem variant="destructive" onClick={() => run(() => removeMember(userId))}>Remove {email}</TableRowActionsItem>}
      </TableRowActionsMenu>
    </TableRowActions>
  );
}
