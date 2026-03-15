import { open } from "@tauri-apps/api/dialog";
import {
  createDir,
  exists,
  writeTextFile,
  BaseDirectory
} from "@tauri-apps/api/fs";
import { sep } from "@tauri-apps/api/path";
import{ createSnapshot, getSnapshotPath } from "./snapshotUtils";
import { appDataDir } from "@tauri-apps/api/path";
import { invoke } from "@tauri-apps/api/tauri";
import { checkAndReadFile, jsonFilePath } from "./pmaDataUtils";



export async function createNewProject(
  projectTitle: string,
  answers: ExtraProjectInfo
): Promise<void> {
  const selectedPath = (await open({
    directory: true,
    multiple: false,
    title: "Select a directory to save your new project",
  })) as string;

  if (selectedPath && projectTitle) {
    console.log("Selected path:", selectedPath);
    const newDirName = projectTitle.replace(/\s/g, "_").toLowerCase();
    let fullPath = `${selectedPath}${sep}${newDirName}`;
    let directoryExists = await exists(fullPath);

    // Check if the directory exists and append a number to make a unique name
    let counter = 1;
    while (directoryExists) {
      const newDirNameWithNumber = `${newDirName}_${counter}`;
      fullPath = `${selectedPath}${sep}${newDirNameWithNumber}`;
      directoryExists = await exists(fullPath);
      counter++;
    }

    // Once a unique directory name is found, create it
    try {
      await createDir(fullPath, { recursive: true });

      const projectData: ProjectData = {
        title: projectTitle,
        safeTitle: projectTitle.replace(/\s/g, "_").toLowerCase(),
        dirPath: fullPath,
        createdAt: new Date().getTime(),
        modifiedAt: new Date().getTime(),
        type: answers.typeOfProject,
        medium: answers.medium,
        extraInfo: answers,
        lastSelected: new Date().getTime(),
        files: [],
        ideas: [],
      };

      const snapshot = await createSnapshot(projectData);
      const appDataPath = await appDataDir();
      const snapshotDirPath = await getSnapshotPath(projectData.safeTitle, false); 
      const snapshotFilePath = await getSnapshotPath(projectData.safeTitle, true); 
      
      // Ensure the snapshot directory exists before trying to write the file
      await createDir(snapshotDirPath, { recursive: true });
      
      // Write the snapshot to the file
      await writeTextFile(snapshotFilePath, JSON.stringify(snapshot, null, 2), {
        dir: BaseDirectory.App,
      });
      
      // Add the new project to pma.json
      const projects = (await checkAndReadFile()) as ProjectData[];
      projects.push(projectData);
      
      const filePath = await jsonFilePath();
      await writeTextFile(filePath, JSON.stringify(projects, null, 2), {
        dir: BaseDirectory.App,
      });
      
      // Initialize the folder and add to allowed scope
      await invoke("init_folder", { path: fullPath, appDataDir: appDataPath });
      
      console.log("Project added to pma.json:", filePath);
    } catch (error: any) {
      console.error("Failed to create directory:", error.message || error);
    }
  } else {
    console.log("No path selected or new project data not found.");
  }
}
