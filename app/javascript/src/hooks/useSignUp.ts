import { useMutation } from "@tanstack/react-query";
import useFetch from "./useFetch";

interface SignUpParams {
  first_name: string;
  last_name: string;
  username: string;
  email_address: string;
  password: string;
}

interface SignUpResponse {
  redirect_url: string;
}

const useSignUp = () => {
  const { fetchData } = useFetch({ url: "/sign_up", method: "POST" });

  return useMutation<SignUpResponse, Error, SignUpParams>({
    mutationFn: (params) => fetchData({ user: params }),
    onSuccess: (data) => {
      window.location.href = data.redirect_url;
    },
  });
};

export default useSignUp;
