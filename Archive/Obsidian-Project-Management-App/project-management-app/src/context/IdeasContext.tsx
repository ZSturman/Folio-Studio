import { createContext, useContext, useEffect, useState } from "react";
import { useProjectsContext } from "./ProjectsContext";
import { updateSelectedProject } from "../utils";

// Create the Type of the Context
type IdeaContextType = {
  projectIdeas: ProjectIdea[];
  setProjectIdeas: (projectIdeas: ProjectIdea[]) => void;
  selectedProjectIdeas: ProjectIdea[];
  setSelectedProjectIdeas: (selectedProjectIdeas: ProjectIdea[]) => void;
  addNewIdeaToProject: (newIdea: UserInputProjectIdea) => void;
  handleIdeaClick: (idea: ProjectIdea) => void;
  deleteProjectIdea: (idea: ProjectIdea) => void;
};

// Create the default values to be used in the context
const defaultValue: IdeaContextType = {
  projectIdeas: [],
  setProjectIdeas: () => {},
  selectedProjectIdeas: [],
  setSelectedProjectIdeas: () => {},
  addNewIdeaToProject: () => {},
  handleIdeaClick: () => {},
  deleteProjectIdea: () => {},
};

// Create context using the type you just created
export const IdeaContext = createContext<IdeaContextType>(defaultValue);

// Create the type for the provider
type IdeaContextProviderProps = {
  children: React.ReactNode;
};

// Create a Provider for the context
const IdeaContextProvider: React.FC<IdeaContextProviderProps> = ({
  children,
}) => {
  const { selectedProject, setSelectedProject } = useProjectsContext();

  const [projectIdeas, setProjectIdeas] = useState<ProjectIdea[]>(
    selectedProject.project.ideas || []
  );
  const [selectedProjectIdeas, setSelectedProjectIdeas] = useState<
    ProjectIdea[]
  >([]);

  useEffect(() => {
    setProjectIdeas(selectedProject.project.ideas || []);
  }, [selectedProject.project]);

  useEffect(() => {
    setSelectedProjectIdeas([]);
  }, [selectedProject.project.id]);

  const addNewIdeaToProject = async (newIdea: UserInputProjectIdea) => {
    const projectIdeaToAdd: ProjectIdea = {
      ...newIdea,
      title: newIdea.content[0].toUpperCase() + newIdea.content.slice(1, 20),
      createdAt: Date.now(),
      modifiedAt: Date.now(),
      connections: [],
      projectLocation: null,
      fileLocation: null,
      id: (Date.now() + Math.random()).toString(),
    };

    const updatedProject: ProjectData = {
      ...selectedProject.project,
      ideas: selectedProject.project.ideas
        ? [...selectedProject.project.ideas, projectIdeaToAdd]
        : [projectIdeaToAdd],
    };

    const selectedIdeas = selectedProjectIdeas;

    await updateSelectedProject(updatedProject);

    setSelectedProject({
      project: updatedProject,
      projectFiles: selectedProject.projectFiles,
    });
    setSelectedProjectIdeas([...selectedIdeas, projectIdeaToAdd]);
  };

  const handleIdeaClick = (idea: ProjectIdea) => {
    const isSelected = selectedProjectIdeas.some(
      (selectedIdea) => selectedIdea.id === idea.id
    );
    if (isSelected) {
      const updatedIdeas = selectedProjectIdeas.filter(
        (selectedIdea) => selectedIdea.id !== idea.id
      );
      setSelectedProjectIdeas(updatedIdeas);
    } else {
      const updatedIdeas = [...selectedProjectIdeas, idea];
      setSelectedProjectIdeas(updatedIdeas);
    }
  };

  const deleteProjectIdea = async (idea: ProjectIdea) => {
    const updatedIdeas = projectIdeas.filter(
      (projectIdea) => projectIdea.id !== idea.id
    );

    const updatedProject: ProjectData = {
      ...selectedProject.project,
      ideas: updatedIdeas,
      deletedIdeas: [...selectedProject.project.deletedIdeas, idea],
    };

    const selectedIdeas = selectedProjectIdeas.filter(
      (selectedIdea) => selectedIdea.id !== idea.id
    );

    await updateSelectedProject(updatedProject);

    setSelectedProject({
      project: updatedProject,
      projectFiles: selectedProject.projectFiles,
    });
    setSelectedProjectIdeas(selectedIdeas);
  };

  return (
    <IdeaContext.Provider
      value={{
        projectIdeas,
        setProjectIdeas,
        selectedProjectIdeas,
        setSelectedProjectIdeas,
        addNewIdeaToProject,
        handleIdeaClick,
        deleteProjectIdea,
      }}
    >
      {children}
    </IdeaContext.Provider>
  );
};

// Create a custom hook to consume the context
const useIdeaContext = () => {
  const context = useContext(IdeaContext);
  if (!context) {
    throw new Error("useIdeaContext must be used within a IdeaContextProvider");
  }
  return context;
};

export { IdeaContextProvider, useIdeaContext };
