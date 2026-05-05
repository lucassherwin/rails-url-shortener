import React, { useState } from "react";
import Alert from "../../design-system/Alert";
import FormCard from "../../design-system/FormCard";
import Input from "../../design-system/Input";
import Icon from "../../design-system/Icon";
import TextLink from "../../design-system/TextLink";
import SubmitButton from "../../design-system/Button";
import useLogin from "../../hooks/useLogin";

interface LoginFormProps {
  newPasswordPath: string;
}

const LoginForm: React.FC<LoginFormProps> = ({ newPasswordPath }) => {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const { mutate, error, isPending } = useLogin();

  const handleSubmit = (e: React.SyntheticEvent<HTMLFormElement>) => {
    e.preventDefault();
    mutate({ email_address: email, password });
  };

  return (
    <FormCard
      title="Login"
      subtitle="Please sign in to continue"
      onSubmit={handleSubmit}
    >
      {error && (
        <Alert description={error.message} type="error" className="mt-2" />
      )}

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

      <div className="mt-4 text-left">
        <TextLink
          linkText="Forget password?"
          onClick={() => {
            window.location.href = newPasswordPath;
          }}
        />
      </div>

      <SubmitButton label="Login" disabled={isPending} />

      <TextLink
        prompt="Don't have an account?"
        linkText="Click here"
        onClick={() => {
          window.location.href = "/sign_up/new";
        }}
      />
    </FormCard>
  );
};

export default LoginForm;
