import { invoke } from "@tauri-apps/api";
import { exists, readDir } from "@tauri-apps/api/fs";


export const getProjectFiles = async (
  project: ProjectData
): Promise<ProjectFile[]> => {
  const projectPath = project.dirPath;

  try {
    const files = await readDir(projectPath, { recursive: true });
    
    // Filter out dot files and directories
    const filteredFiles = files.filter((file) => !file.name?.startsWith("."));

    const projectFiles: ProjectFile[] = filteredFiles.map((file) => ({
      fileName: file.name ?? "",
      fileType: file.children ? "directory" : "file",
      fileExtension: file.name ? file.name.split(".").pop() ?? "" : "",
      filePath: file.path,
    }));


    return projectFiles;
  } catch (error: any) {
    console.error("Error getting project files:", error.message || error);
    return []
  }
};

export const getFileData = async (
  projectFile: ProjectFile
): Promise<ProjectFile> => {
  const loadedFile = {
    file_name: projectFile.fileName,
    file_type: projectFile.fileType,
    file_extension: projectFile.fileExtension,
    file_path: projectFile.filePath,
  };

  const filePath = loadedFile.file_path;
  console.log("File path", filePath);

  try {
    // Read file contents only if the extension is .md or .txt
    let fileContents = "";
    if (["md", "txt"].includes(loadedFile.file_extension)) {
      fileContents = await invoke<string>("read_file", { path: filePath });
      console.log("File contents:", fileContents);
    }


    const fileData: ProjectFile = {
      fileName: loadedFile.file_name,
      filePath: loadedFile.file_path,
      fileType: loadedFile.file_type,
      fileExtension: loadedFile.file_extension,
      contents: fileContents,
    };

    return fileData;
  } catch (error: any) {
    console.error("Error reading file data:", error.message || error);
    throw error;
  }
};