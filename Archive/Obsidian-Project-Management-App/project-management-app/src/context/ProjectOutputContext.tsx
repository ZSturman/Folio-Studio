import { createContext, useContext, useEffect, useState } from "react";
import { useIdeaContext } from "./IdeasContext";

// Create the Type of the Context
type ProjectOutputContextType = {
  ideas: ProjectIdea[];
};

// Create the default values to be used in the context
const defaultValue: ProjectOutputContextType = {
  ideas: [],
};

// Create context using the type you just created
export const ProjectOutputContext = createContext<ProjectOutputContextType>(defaultValue);

// Create the type for the provider
type ProjectOutputProviderProps = {
  children: React.ReactNode;
};

// Create a Provider for the context
const ProjectOutputProvider: React.FC<ProjectOutputProviderProps> = ({ children }) => {
  const { projectIdeas } = useIdeaContext();
  const [usedProjectIdeas, setUsedProjectIdeas] = useState<ProjectIdea[]>([]);

  useEffect(() => {
    const updatedUsedProjectIdeas = projectIdeas.filter((idea) => idea.projectLocation === "output");
    setUsedProjectIdeas(updatedUsedProjectIdeas);
  }, [projectIdeas]);

  return (
    <ProjectOutputContext.Provider
      value={{
        ideas: usedProjectIdeas,
      }}
    >
      {children}
    </ProjectOutputContext.Provider>
  );
};

// Create a custom hook to consume the context
const useProjectOutputContext = () => {
  const context = useContext(ProjectOutputContext);
  if (!context) {
    throw new Error("useProjectOutputContext must be used within a ProjectOutputProvider");
  }
  return context;
};

export { ProjectOutputProvider, useProjectOutputContext };
