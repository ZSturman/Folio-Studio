#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use serde::Serialize;
use serde_json::json;
use std::fs;
use std::path::PathBuf;
use std::time::{SystemTime, UNIX_EPOCH};
use tauri::command;
use tauri::api::path::{app_data_dir};
use tauri::Config;

#[derive(Serialize)]
struct ProjectFile {
    file_name: String,
    file_type: String,
    file_extension: String,
    file_path: String,
}

fn get_file_type(path: &std::path::Path) -> String {
    if path.is_dir() {
        "directory".to_string()
    } else {
        "file".to_string()
    }
}

fn get_file_extension(path: &std::path::Path) -> String {
    path.extension()
        .and_then(std::ffi::OsStr::to_str)
        .unwrap_or("")
        .to_string()
}

#[command]
fn read_file(path: String) -> Result<String, String> {
    fs::read_to_string(&path).map_err(|e| e.to_string())
}

#[command]
fn metadata(path: String) -> Result<serde_json::Value, String> {
    match fs::metadata(&path) {
        Ok(metadata) => {
            let size = metadata.len();
            let created_at = metadata.created().unwrap_or(SystemTime::now())
                .duration_since(UNIX_EPOCH).unwrap().as_secs();
            let modified_at = metadata.modified().unwrap_or(SystemTime::now())
                .duration_since(UNIX_EPOCH).unwrap().as_secs();
            
            Ok(json!({
                "size": size,
                "createdAt": created_at,
                "modifiedAt": modified_at,
            }))
        },
        Err(e) => Err(e.to_string()),
    }
}

#[command]
fn get_files(path: String) -> Result<Vec<ProjectFile>, String> {
    match fs::read_dir(&path) {
        Ok(entries) => {
            let mut files = Vec::new();
            for entry in entries {
                let entry = entry.unwrap();
                let path = entry.path();
                if path.is_file() {
                    files.push(ProjectFile {
                        file_name: entry.file_name().into_string().unwrap(),
                        file_type: get_file_type(&path),
                        file_extension: get_file_extension(&path),
                        file_path: path.to_str().unwrap().to_string(),
                    });
                }
            }
            Ok(files)
        },
        Err(e) => Err(e.to_string()),
    }
}

fn get_snapshot_path(config: &tauri::Config, project_safe_title: &str, include_file_name: bool) -> Result<PathBuf, String> {
    let app_data_path = app_data_dir(config).ok_or("Unable to get app data directory")?;
    let mut path = app_data_path.join("projects").join(project_safe_title).join("snapshots");

    if include_file_name {
        path.push(format!("{}.json", SystemTime::now().duration_since(UNIX_EPOCH).unwrap().as_secs()));
    }
    Ok(path)
}

#[command]
fn init_folder(config: tauri::Config, project_safe_title: String) -> Result<(), String> {
    let path = get_snapshot_path(&config, &project_safe_title, false)?;
    if !PathBuf::from(&path).exists() {
        fs::create_dir_all(&path).map_err(|e| e.to_string())?;
    }
    let snapshot_file = get_snapshot_path(&config, &project_safe_title, true)?;
    let snapshot = create_snapshot(path.to_str().ok_or("Invalid path")?)?;
    fs::write(snapshot_file, snapshot).map_err(|e| e.to_string())?;
    Ok(())
}


fn create_snapshot(path: &str) -> Result<String, String> {
    let mut snapshot = vec![];
    for entry in fs::read_dir(path).map_err(|e| e.to_string())? {
        let entry = entry.map_err(|e| e.to_string())?;
        let metadata = entry.metadata().map_err(|e| e.to_string())?;
        let file_type = if metadata.is_file() {
            "file"
        } else if metadata.is_dir() {
            "directory"
        } else {
            "other"
        };
        snapshot.push(json!({
            "name": entry.file_name().to_string_lossy(),
            "type": file_type,
            "modified": metadata.modified().unwrap_or(SystemTime::now()).duration_since(UNIX_EPOCH).unwrap().as_secs(),
        }));
    }
    serde_json::to_string(&snapshot).map_err(|e| e.to_string())
}

#[derive(Serialize)]
struct FileMetadata {
  modified: u64,
}

#[tauri::command]
fn get_file_metadata(path: String) -> Result<FileMetadata, String> {
  let metadata = fs::metadata(&path).map_err(|e| e.to_string())?;
  let modified_time = metadata.modified().map_err(|e| e.to_string())?;
  let duration = modified_time.duration_since(SystemTime::UNIX_EPOCH).map_err(|e| e.to_string())?;
  Ok(FileMetadata {
    modified: duration.as_secs(),
  })
}


fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![metadata, get_files, read_file, init_folder, get_file_metadata])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
