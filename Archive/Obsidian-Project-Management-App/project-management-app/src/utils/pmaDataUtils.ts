import {
    readTextFile,
    writeTextFile,
    createDir,
    exists
  } from "@tauri-apps/api/fs";
  import { appDataDir } from "@tauri-apps/api/path";
  


export const jsonFilePath = async (): Promise<string> => {
    const dir = await appDataDir();
    const filePath = `${dir}pma.json`;
    return filePath;
  };
  
  export const ensureDirectoryExists = async (dir: string): Promise<void> => {
    const dirExists = await exists(dir);
    if (!dirExists) {
      console.log("Directory does not exist. Creating directory:", dir);
      await createDir(dir, { recursive: true });
    }
  };
  
  export const checkAndReadFile = async (): Promise<ProjectData[]> => {
    try {
      const filePath = await jsonFilePath();
      const dirPath = filePath.substring(0, filePath.lastIndexOf('/'));
  
      await ensureDirectoryExists(dirPath);
  
      const fileExists = await exists(filePath);
      
      if (!fileExists) {
        // console.log("pma.json does not exist. Creating a new file.");
        await writeTextFile(filePath, JSON.stringify([]));
        return [];
      } else {
        // console.log("pma.json exists. Reading file contents.");
        const fileContent = await readTextFile(filePath);
        // console.log("File content:", fileContent);
        return JSON.parse(fileContent) as ProjectData[];
      }
    } catch (error: any) {
      console.error("Error reading pma.json:", error.message || error);
      if (error.stack) {
        console.error("Error stack:", error.stack);
      }
      return [];
    }
  };

  export const addProjectToPmaJson = async (projectData: ProjectData) => {
    try {
      const filePath = await jsonFilePath();
      await writeTextFile(filePath, JSON.stringify(projectData, null, 2));
      console.log("Project added to PMA JSON:", projectData);
    } catch (error: any) {
      console.error("Error adding project to PMA JSON:", error.message || error);
      throw error;
    }
  };

  export const updateLastSelectedProjectData = async (projectData: ProjectData) => {
    try {
      const projects = (await checkAndReadFile()) as ProjectData[];
      const updatedProjects = projects.map((project) => {
        return project.safeTitle === projectData.safeTitle
          ? { ...project, lastSelected: new Date().getTime() }
          : project;
      });
      const filePath = await jsonFilePath();
      await writeTextFile(filePath, JSON.stringify(updatedProjects, null, 2));
    } catch (error: any) {
      console.error("Error updating last selected project data:", error.message || error);
    }
  }

  export const updateSelectedProject = async (newProjectData: ProjectData) => {
    try {
      const projects = (await checkAndReadFile()) as ProjectData[];
      const updatedProjects = projects.map((project) => {
        return project.id === newProjectData.id
          ? newProjectData
          : project;
      });
      const filePath = await jsonFilePath();
      await writeTextFile(filePath, JSON.stringify(updatedProjects, null, 2));
    } catch (error: any) {
      console.error("Error adding idea to project:", error.message || error);
    }
  }

  export const updatePmaDocument = async (projects: ProjectData[]) => {
    try {
      const filePath = await jsonFilePath();
      await writeTextFile(filePath, JSON.stringify(projects, null, 2));
    } catch (error: any) {
      console.error("Error updating PMA document:", error.message || error);
    }
  }