import { BaseDirectory, removeDir, writeTextFile } from "@tauri-apps/api/fs";
import { getSnapshotPath } from "./snapshotUtils";
import { checkAndReadFile, jsonFilePath } from "./pmaDataUtils";

export const getCurrentProject = async (
  projects: ProjectData[]
): Promise<ProjectData> => {
  try {
    const sortedProjects = projects.sort((a, b) => {
      const dateA = new Date(a.lastSelected || a.modifiedAt || a.createdAt);
      const dateB = new Date(b.lastSelected || b.modifiedAt || b.createdAt);
      return dateB.getTime() - dateA.getTime();
    });

    return sortedProjects[0];
  } catch (error: any) {
    console.error("Error getting current project:", error.message || error);
    throw error;
  }
};

export const checkProjectPathIsUnique = async (
  projects: ProjectData[],
  dirPath: string
): Promise<boolean> => {
  try {
    const projectExists = projects.some((project) => project.dirPath === dirPath);
    return !projectExists;
  } catch (error: any) {
    console.error("Error checking project path uniqueness:", error.message || error);
    return false;
  }
}


export async function deleteProject(projectData: ProjectData): Promise<void> {
  try {
    // Read the existing projects from pma.json
    const projects = (await checkAndReadFile()) as ProjectData[];

    // Filter out the project to be deleted
    const updatedProjects = projects.filter(
      (project) => project.safeTitle !== projectData.safeTitle
    );

    // Get the file path of pma.json
    const filePath = await jsonFilePath();

    // Write the updated projects back to pma.json
    await writeTextFile(filePath, JSON.stringify(updatedProjects, null, 2), {
      dir: BaseDirectory.App,
    });

    // Get the snapshot directory path
    const snapshotDirPath = await getSnapshotPath(projectData.safeTitle, false);

    // Remove the snapshot directory and its contents
    await removeDir(snapshotDirPath, { recursive: true });

    console.log(
      `Project "${projectData.title}" and its snapshots have been deleted`
    );
  } catch (error: any) {
    console.error("Failed to delete project:", error.message || error);
  }
}


