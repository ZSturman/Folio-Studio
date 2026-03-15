import { exists } from "@tauri-apps/api/fs";
import { getProjectFiles, updateLastSelectedProjectData } from "../utils";
import {useProjectsContext} from "../context/ProjectsContext";


const ProjectsList = () => {

  const { projects, selectedProject, setSelectedProject, setShowCantFindPathModal } = useProjectsContext();

  const handleSelectProject = async (project: ProjectData) => {
    updateLastSelectedProjectData(project);
    try {
      const projectDirectoryExists = await exists(project.dirPath);
      if (!projectDirectoryExists) {
        console.log(`Project directory does not exist: ${project.dirPath}`);
        setShowCantFindPathModal(true);
      } else {
        console.log(`Project directory exists: ${project.dirPath}`);
        setShowCantFindPathModal(false);
      }
      const projectFiles = await getProjectFiles(project);
      setSelectedProject({ project: project, projectFiles });

    } catch (error: any) {
      console.error("Error selecting project:", error.message || error);
    }
  };

  return (
    <div className="">
      <div className="flex flex-col">
        {projects.map((project, index) => (
          <div key={index} className={` ${selectedProject.project.safeTitle === project.safeTitle ? "bg-black bg-opacity-50" : ""}`}>
            <button
              className="p-2 rounded-md m-1"
              onClick={() => handleSelectProject(project)}
            >
              {project.title}
            </button>
          </div>
        ))}
      </div>
    </div>
  );
};

export default ProjectsList;
