import "./App.css";
import AppLayout from "./layoutComponents/AppLayout";
import { UiLayoutProvider } from "./context/UiContext";
import { ProjectProvider } from "./context/ProjectsContext";
import { IdeaContextProvider } from "./context/IdeasContext";
import ErrorBoundary from "./utils/ErrorBoundary";
import { ProjectOutputProvider } from "./context/ProjectOutputContext";

function App() {
  return (
    <ErrorBoundary>
      <ProjectProvider>
        <IdeaContextProvider>
          <ProjectOutputProvider>
            <UiLayoutProvider>
              <AppLayout />
            </UiLayoutProvider>
          </ProjectOutputProvider>
        </IdeaContextProvider>
      </ProjectProvider>
    </ErrorBoundary>
  );
}

export default App;
