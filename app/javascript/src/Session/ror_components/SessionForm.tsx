import React, { useState } from "react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import LoginForm from "../components/LoginForm";

interface SessionFormProps {
  newPasswordPath: string;
}

const SessionForm: React.FC<SessionFormProps> = (props) => {
  const [queryClient] = useState(() => new QueryClient());

  return (
    <QueryClientProvider client={queryClient}>
      <LoginForm {...props} />
    </QueryClientProvider>
  );
};

export default SessionForm;
