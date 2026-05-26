import { invoke } from "@tauri-apps/api/core";

type PortalRequestOptions = {
  method?: string;
  body?: any;
  raw?: boolean;
};

type PortalUploadFields = Record<string, string>;

const isTauri = typeof window !== "undefined" && (window as any).__TAURI__ !== undefined;

async function fileToBase64(file: File): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => {
      const result = reader.result;
      if (typeof result === "string") {
        const base64 = result.split(",")[1] ?? "";
        resolve(base64);
      } else {
        reject(new Error("Unable to read file content."));
      }
    };
    reader.onerror = () => {
      reject(new Error("Unable to read file content."));
    };
    reader.readAsDataURL(file);
  });
}

async function invokePortalRequest(url: string, opts?: PortalRequestOptions): Promise<string> {
  const requestPayload: Record<string, any> = {
    url,
    method: opts?.method ? opts.method.toUpperCase() : "GET",
  };

  if (opts?.body !== undefined) {
    requestPayload.jsonBody = opts.body;
  }

  return await invoke<string>("portal_request", { request: requestPayload });
}

export async function portalRequest<T = any>(url: string, opts?: PortalRequestOptions): Promise<T> {
  if (isTauri) {
    const responseText = await invokePortalRequest(url, opts);
    if (opts?.raw) {
      return responseText as unknown as T;
    }

    try {
      return JSON.parse(responseText) as T;
    } catch (error) {
      throw new Error(`Tauri portal response is not valid JSON: ${error}`);
    }
  }

  throw new Error(
    "Secure portal requests require the Tauri desktop runtime. " +
    "Do not use this endpoint directly from browser mode."
  );
}

export async function portalUpload<T = any>(
  url: string,
  file: File,
  fieldName: string,
  fields?: PortalUploadFields
): Promise<T> {
  if (isTauri) {
    const base64Content = await fileToBase64(file);
    const requestPayload = {
      url,
      method: "POST",
      multipart: {
        file: {
          fieldName,
          fileName: file.name,
          mimeType: file.type || "application/octet-stream",
          base64Content,
        },
        fields: fields || {},
      },
    };

    const responseText = await invoke<string>("portal_request", { request: requestPayload });
    return JSON.parse(responseText) as T;
  }

  throw new Error(
    "Secure portal uploads require the Tauri desktop runtime. " +
    "Do not use this endpoint directly from browser mode."
  );
}
