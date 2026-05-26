// Learn more about Tauri commands at https://tauri.app/develop/calling-rust/
use std::collections::HashMap;

use base64::engine::general_purpose;
use base64::Engine;
use dotenvy::dotenv;
use reqwest::blocking::{multipart::{Form, Part}, Client};
use serde::Deserialize;

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct PortalFile {
    field_name: String,
    file_name: String,
    mime_type: String,
    base64_content: String,
}

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct PortalMultipart {
    file: PortalFile,
    fields: Option<HashMap<String, String>>,
}

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct PortalRequest {
    url: String,
    method: Option<String>,
    json_body: Option<serde_json::Value>,
    multipart: Option<PortalMultipart>,
}

#[tauri::command]
fn portal_request(request: PortalRequest) -> Result<String, String> {
    dotenv().ok();

    let portal_key = std::env::var("TAURI_PORTAL_KEY")
        .map_err(|_| "Portal key is not configured for the Tauri backend.".to_string())?;

    let client = Client::new();
    let method = request.method.as_deref().unwrap_or("GET").to_uppercase();
    let mut builder = client
        .request(method.parse().map_err(|err| format!("Invalid HTTP method: {}", err))?, &request.url)
        .header("X-Portal-Key", portal_key);

    if let Some(multipart) = request.multipart {
        let file_bytes = general_purpose::STANDARD
            .decode(&multipart.file.base64_content)
            .map_err(|err| format!("Failed to decode file content: {}", err))?;

        let part = Part::bytes(file_bytes)
            .file_name(multipart.file.file_name)
            .mime_str(&multipart.file.mime_type)
            .map_err(|err| format!("Invalid MIME type: {}", err))?;

        let mut form = Form::new().part(multipart.file.field_name, part);
        if let Some(fields) = multipart.fields {
            for (key, value) in fields {
                form = form.text(key, value);
            }
        }

        builder = builder.multipart(form);
    } else if let Some(body) = request.json_body {
        builder = builder.json(&body);
    }

    let response = builder
        .send()
        .map_err(|err| format!("Network request failed: {}", err))?;

    let status = response.status();
    let response_text = response
        .text()
        .map_err(|err| format!("Failed to read response body: {}", err))?;

    if !status.is_success() {
        return Err(format!("{}: {}", status.as_u16(), response_text));
    }

    Ok(response_text)
}

#[tauri::command]
fn greet(name: &str) -> String {
    format!("Hello, {}! You've been greeted from Rust!", name)
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_opener::init())
        .invoke_handler(tauri::generate_handler![greet, portal_request])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
