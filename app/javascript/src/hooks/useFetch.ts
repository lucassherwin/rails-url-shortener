export class ApiError extends Error {
  errors: string[];
  fieldErrors?: Record<string, string[]>;

  constructor(errors: string[], fieldErrors?: Record<string, string[]>) {
    super(errors.join(". "));
    this.errors = errors;
    this.fieldErrors = fieldErrors;
  }
}

interface UseFetchProps {
  url: string;
  method?: string;
  body?: any;
}

const useFetch = ({ url, method = "GET", body }: UseFetchProps) => {
  const csrfToken = () =>
    document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')
      ?.content ?? "";

  const fetchData = async (variables?: unknown) => {
    const resolvedBody = variables ?? body;
    try {
      const response = await fetch(url, {
        method: method,
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
          "X-CSRF-Token": csrfToken(),
        },
        body:
          method !== "GET" && resolvedBody
            ? JSON.stringify(resolvedBody)
            : undefined,
      });

      if (!response.ok) {
        const data = await response.json().catch(() => null);
        const fieldErrors = data?.errors as
          | Record<string, string[]>
          | undefined;

        if (fieldErrors && typeof fieldErrors === "object") {
          const flatErrors = ([] as string[]).concat(
            ...Object.values(fieldErrors),
          );

          throw new ApiError(flatErrors, fieldErrors);
        }

        throw new ApiError(["Something went wrong"]);
      }

      return await response.json();
    } catch (err) {
      throw err instanceof Error ? err : new Error("An unknown error occurred");
    }
  };

  return { fetchData };
};

export default useFetch;
