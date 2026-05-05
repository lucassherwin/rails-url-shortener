import { useMutation } from "@tanstack/react-query";
import useFetch from "./useFetch";

interface LoginParams {
  email_address: string;
  password: string;
}

interface LoginResponse {
  redirect_url: string;
}

const useLogin = () => {
  const { fetchData } = useFetch({ url: "/session", method: "POST" });

  return useMutation<LoginResponse, Error, LoginParams>({
    mutationFn: (params) => fetchData({ user: params }),
    onSuccess: (data) => {
      window.location.href = data.redirect_url;
    },
  });
};

export default useLogin;
