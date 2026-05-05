import React, { useState } from "react";
import Alert from "../../design-system/Alert";
import FormCard from "../../design-system/FormCard";
import Input from "../../design-system/Input";
import Icon from "../../design-system/Icon";
import TextLink from "../../design-system/TextLink";
import SubmitButton from "../../design-system/Button";
import useSignUp from "../../hooks/useSignUp";
import { ApiError } from "../../hooks/useFetch";

const PRIVATE_FIELDS = new Set(["email_address", "password", "base"]);

const SignUpForm: React.FC = () => {
  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [username, setUsername] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const { mutate, error, isPending } = useSignUp();

  const fieldErrors = error instanceof ApiError ? error.fieldErrors : undefined;

  const alertErrors = fieldErrors
    ? Object.entries(fieldErrors)
        .filter(([field]) => PRIVATE_FIELDS.has(field))
        .reduce<string[]>((acc, [, errs]) => acc.concat(errs), [])
    : error
      ? [error.message]
      : [];

  const fieldError = (field: string) => fieldErrors?.[field]?.[0];

  const handleSubmit = (e: React.SyntheticEvent<HTMLFormElement>) => {
    e.preventDefault();
    mutate({
      first_name: firstName,
      last_name: lastName,
      username,
      email_address: email,
      password,
    });
  };

  return (
    <FormCard
      title="Sign up"
      subtitle="Please sign up to continue"
      onSubmit={handleSubmit}
    >
      {alertErrors.length > 0 && (
        <Alert
          description={alertErrors.join(". ")}
          type="error"
          className="mt-2"
        />
      )}

      <Input
        icon={<Icon name="person" size={16} className="text-white/60" />}
        type="text"
        name="user[first_name]"
        placeholder="First Name"
        value={firstName}
        onChange={(e) => setFirstName(e.target.value)}
        required
        spacing="mt-6"
        error={!!fieldError("first_name")}
        helperText={fieldError("first_name")}
      />

      <Input
        icon={<Icon name="person" size={16} className="text-white/60" />}
        type="text"
        name="user[last_name]"
        placeholder="Last Name"
        value={lastName}
        onChange={(e) => setLastName(e.target.value)}
        required
        error={!!fieldError("last_name")}
        helperText={fieldError("last_name")}
      />

      <Input
        icon={<Icon name="person" size={16} className="text-white/60" />}
        type="text"
        name="user[username]"
        placeholder="Username"
        value={username}
        onChange={(e) => setUsername(e.target.value)}
        required
        error={!!fieldError("username")}
        helperText={fieldError("username")}
      />

      <Input
        icon={<Icon name="email" size={14} className="text-white/75" />}
        type="email"
        name="user[email_address]"
        placeholder="Email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        required
      />

      <Input
        icon={<Icon name="password" size={14} className="text-white/75" />}
        type="password"
        name="user[password]"
        placeholder="Password"
        value={password}
        onChange={(e) => setPassword(e.target.value)}
        required
      />

      <SubmitButton label="Sign up" disabled={isPending} />

      <TextLink
        prompt="Already have an account?"
        linkText="click here"
        onClick={() => {
          window.location.href = "/session/new";
        }}
      />
    </FormCard>
  );
};

export default SignUpForm;
