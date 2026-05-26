export const BASE_URL = import.meta.env.VITE_API_BASE || "https://inkai-api.sneppec97.workers.dev";

export const apiUrl = (path: string) => {
  if (!path) return BASE_URL;
  return path.startsWith("/") ? `${BASE_URL}${path}` : `${BASE_URL}/${path}`;
};
