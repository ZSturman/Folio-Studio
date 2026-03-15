import { createContext, useContext, useEffect, useState } from "react";
import { defaultProject } from "../defaults/defaultProject";
import { open, confirm } from "@tauri-apps/api/dialog";
import {
  checkAndReadFile,
  checkProjectPathIsUnique,
  createNewProject,
  deleteProject,
  getCurrentProject,
  getProjectFiles,
  updatePmaDocument,
} from "../utils";
import { exists } from "@tauri-apps/api/fs";

// Create the Type of the Context
type ProjectsContextType = {
  projects: ProjectData[];
  setProjects: (projects: ProjectData[]) => void;
  selectedProject: { project: ProjectData; projectFiles: ProjectFile[] };
  setSelectedProject: (selectedProject: {
    project: ProjectData;
    projectFiles: ProjectFile[];
  }) => void;
    handleAddProject: (projectTitle: string, answers: ExtraProjectInfo) => void;
    handleDeleteProject: (project: ProjectData) => void;
    handleSpecifyNewPath: () => void;
    showCantFindPathModal: boolean;
    modalHeader: string;
    setShowCantFindPathModal: (show: boolean) => void;

};

// Create the default values to be used in the context
const defaultValue: ProjectsContextType = {
  projects: [defaultProject],
  setProjects: () => {},
    selectedProject: { project: defaultProject, projectFiles: [] },
    setSelectedProject: () => {},
    handleAddProject: () => {},
    handleDeleteProject: () => {},
    handleSpecifyNewPath: () => {},
    showCantFindPathModal: false,
    modalHeader: "",
    setShowCantFindPathModal: () => {},
};

// Create context using the type you just created
export const ProjectsContext = createContext<ProjectsContextType>(defaultValue);

// Create the type for the provider
type ProjectProviderProps = {
  children: React.ReactNode;
};

// Create a Provider for the context
const ProjectProvider: React.FC<ProjectProviderProps> = ({ children }) => {
  const [projects, setProjects] = useState<ProjectData[]>([defaultProject]);
  const [selectedProject, setSelectedProject] = useState<{
    project: ProjectData;
    projectFiles: ProjectFile[];
  }>({ project: defaultProject, projectFiles: [] });
  const [showCantFindPathModal, setShowCantFindPathModal] = useState(false);
    const [modalHeader, setModalHeader] = useState(""); 

    useEffect(() => {
      const getProjects = async () => {
        try {
          const jsonProjects = await checkAndReadFile();
          if (jsonProjects.length === 0) {
            return;
          }
          setProjects(jsonProjects);
          const currentProject = await getCurrentProject(jsonProjects);
          const projectDirectoryExists = await exists(currentProject.dirPath);
          if (!projectDirectoryExists) {
            setShowCantFindPathModal(true);
          } else {
            setShowCantFindPathModal(false);
          }
          const projectFiles = await getProjectFiles(currentProject);
          setSelectedProject({ project: currentProject, projectFiles });
        } catch (error: any) {
          console.error("Error selecting project:", error.message || error);
        }
      };
      getProjects();
    }, []);

    useEffect(() => {
      if (showCantFindPathModal) {
        if (selectedProject.project.extraInfo.pathFound !== false) {
          const updatedSelectedProject: ProjectData = selectedProject.project;
          const projectFIles = selectedProject.projectFiles;
          updatedSelectedProject.extraInfo.pathFound = false;
          setSelectedProject({
            project: updatedSelectedProject,
            projectFiles: projectFIles,
          });
        }
      }
    }, [selectedProject, showCantFindPathModal]);

    useEffect(() => {
      const checkForCUrrentProject = async () => {
        if (
          selectedProject.project.extraInfo.userGenerated === false &&
          projects.length > 0
        ) {
          const currentProject = await getCurrentProject(projects);
          if (currentProject) {
            setSelectedProject({ project: currentProject, projectFiles: [] });
          }
        }
      };
      checkForCUrrentProject();
    }, [projects]);

    useEffect(() => {
      if (selectedProject.project.extraInfo.userGenerated === false) {
        return;
      }
      const updatedProjects = projects.map((project) => {
        return project.safeTitle === selectedProject.project.safeTitle
          ? selectedProject.project
          : project;
      });
  
      updatePmaDocument(updatedProjects);
      setProjects(updatedProjects);
    }, [selectedProject.project]);


  const handleAddProject = async (
    projectTitle: string,
    answers: ExtraProjectInfo
  ) => {
    try {
      await createNewProject(projectTitle, answers);
      const jsonProjects = await checkAndReadFile();
      setProjects(jsonProjects);
      const currentProject = await getCurrentProject(jsonProjects);
      if (currentProject) {
        setSelectedProject({ project: currentProject, projectFiles: [] });
      }
    } catch (error: any) {
      console.error("Error adding project:", error.message || error);
    }
  };

  const confirmDelete = async (project: ProjectData) => {
    const confirmed = await confirm(`Are you sure`, {
      title: `Delete ${project.title}?`,
      type: "warning",
    });
    console.log("CONFIRMED: ", confirmed);
    if (confirmed) {
      try {
        await deleteProject(project);
        const jsonProjects = await checkAndReadFile();
        setProjects(jsonProjects);
        const currentProject = await getCurrentProject(jsonProjects);
        if (!currentProject) {
          console.log("Can't find current project");
          setShowCantFindPathModal(false);
        }
      } catch (error: any) {
        console.error("Error deleting project:", error.message || error);
      } finally {
        setSelectedProject({ project: defaultProject, projectFiles: [] });
      }
    }
  };

  const handleDeleteProject = async (project: ProjectData) => {
    await confirmDelete(project);
  };


  const handleSpecifyNewPath = async () => {
    try {
      const selectedPath = (await open({
        directory: true,
        multiple: false,
        title: "Select the directory of your project",
      })) as string;

      if (!selectedPath || !selectedProject) {
        return;
      }

      const projectDirPathUnique = await checkProjectPathIsUnique(
        projects,
        selectedPath
      );
      if (!projectDirPathUnique) {
        setShowCantFindPathModal(false);
        setModalHeader("Path is being used for another project");
        setShowCantFindPathModal(true);
        return;
      }

      if (selectedPath && selectedProject) {
        const updatedProject: ProjectData = {
          ...selectedProject.project,
          dirPath: selectedPath,
          extraInfo: {
            ...selectedProject.project.extraInfo,
            pathFound: true,
          },
        };

        const projectDirectoryExists = await exists(updatedProject.dirPath);
        if (!projectDirectoryExists) {
          setShowCantFindPathModal(true);
        } else {
          setShowCantFindPathModal(false);
        }

        const updatedProjects = projects.map((project) => {
          return project.safeTitle === selectedProject.project.safeTitle
            ? updatedProject
            : project;
        });

        await updatePmaDocument(updatedProjects);
        setProjects(updatedProjects);

        const projectFiles = await getProjectFiles(updatedProject);
        setSelectedProject({ project: updatedProject, projectFiles });
      }
    } catch (error: any) {
      console.error("Error specifying new path:", error.message || error);
    }
  };

  return (
    <ProjectsContext.Provider value={{
        projects,
        setProjects,
        selectedProject,
        setSelectedProject,
        handleAddProject,
        handleDeleteProject,
        handleSpecifyNewPath,
        showCantFindPathModal,
        modalHeader,
        setShowCantFindPathModal,
    }}>{children}</ProjectsContext.Provider>
  );
};

// Create a custom hook to consume the context
const useProjectsContext = () => {
  const context = useContext(ProjectsContext);
  if (!context) {
    throw new Error("useProjectsContext must be used within a ProjectProvider");
  }
  return context;
};

export { ProjectProvider, useProjectsContext };
