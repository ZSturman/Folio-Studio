import React, { createContext, useContext, useEffect, useState } from "react";
import { defaultUserSettings } from "../defaults/defaultUserSettings.tsx";
import { useProjectsContext } from "./ProjectsContext.tsx";
import { useIdeaContext } from "./IdeasContext.tsx";
import SelectedProjectOverview from "../components/SelectedProjectOverview.tsx";
import SelectedIdea from "../components/SelectedIdea.tsx";

import NewProjectWizard from "../components/NewProjectWizard.tsx";
import NewProjectIdea from "../components/NewProjectIdea.tsx";

// Create the Type of the Context
type UiLayoutContextType = {
  toolbarVisibility: UiElement;
  statusBarVisibility: UiElement;
  leftSidebarVisibility: UiElement;
  rightSidebarVisibility: UiElement;
  bottomDrawerVisibility: UiElement;
  selectedProjectVisibility: UiElement;
  toolbarUi: ToolbarProps;
  statusBarUi: ToolbarProps;
  leftSidebarUi: SidebarProps;
  rightSidebarUi: SidebarProps;
  bottomDrawerUi: BottomDrawerProps;
  mainContentAreaUi: React.ReactNode[];
  setToolbarVisibility: React.Dispatch<React.SetStateAction<UiElement>>;
  setStatusBarVisibility: React.Dispatch<React.SetStateAction<UiElement>>;
  setLeftSidebarVisibility: React.Dispatch<React.SetStateAction<UiElement>>;
  setRightSidebarVisibility: React.Dispatch<React.SetStateAction<UiElement>>;
  setBottomDrawerVisibility: React.Dispatch<React.SetStateAction<UiElement>>;
  setSelectedProjectVisibility: React.Dispatch<React.SetStateAction<UiElement>>;
  setShowNewProjectForm: React.Dispatch<React.SetStateAction<boolean>>;
  setNewProjectFormCancelled: React.Dispatch<React.SetStateAction<boolean>>;
  setNewProjectFormSubmitted: React.Dispatch<React.SetStateAction<boolean>>;
  setMainContentAreaUi: React.Dispatch<React.SetStateAction<React.ReactNode[]>>;
  addNewProjectIdeaToMainContentArea: () => void;
  removeNewProjectIdeaFromMainContentArea: () => void;
};

// Create the default values to be used in the context
const defaultValue: UiLayoutContextType = {
  toolbarVisibility: { show: true, height: 48 },
  statusBarVisibility: { show: true, height: 32 },
  leftSidebarVisibility: { show: true, width: 200 },
  rightSidebarVisibility: { show: true, width: 200 },
  bottomDrawerVisibility: { show: true, height: 200 },
  selectedProjectVisibility: { show: true },
  toolbarUi: defaultUserSettings.layout.toolbar,
  statusBarUi: defaultUserSettings.layout.statusBar,
  leftSidebarUi: defaultUserSettings.layout.leftSidebar,
  rightSidebarUi: defaultUserSettings.layout.rightSidebar,
  bottomDrawerUi: defaultUserSettings.layout.bottomDrawer,
  mainContentAreaUi: defaultUserSettings.layout.mainContentArea,
  setToolbarVisibility: () => {},
  setStatusBarVisibility: () => {},
  setLeftSidebarVisibility: () => {},
  setRightSidebarVisibility: () => {},
  setBottomDrawerVisibility: () => {},
  setSelectedProjectVisibility: () => {},
  setShowNewProjectForm: () => {},
  setNewProjectFormCancelled: () => {},
  setNewProjectFormSubmitted: () => {},
  setMainContentAreaUi: () => {},
  addNewProjectIdeaToMainContentArea: () => {},
  removeNewProjectIdeaFromMainContentArea: () => {},
};

// Create context using the type you just created
export const UiLayoutContext = createContext<UiLayoutContextType>(defaultValue);

// Create the type for the provider
type UiLayoutProviderProps = {
  userSettings?: UserSettings;
  children: React.ReactNode;
};

// Create a Provider for the context
const UiLayoutProvider: React.FC<UiLayoutProviderProps> = ({
  userSettings,
  children,
}) => {
  const { selectedProjectIdeas, setSelectedProjectIdeas } = useIdeaContext();
  const { selectedProject } = useProjectsContext();

  userSettings = userSettings || defaultUserSettings;

  const [toolbarVisibility, setToolbarVisibility] = useState<UiElement>({
    show: true,
    height: 48,
  });

  const [statusBarVisibility, setStatusBarVisibility] = useState<UiElement>({
    show: true,
    height: 32,
  });

  const [leftSidebarVisibility, setLeftSidebarVisibility] = useState<UiElement>(
    { show: true, width: 200 }
  );

  const [rightSidebarVisibility, setRightSidebarVisibility] =
    useState<UiElement>({ show: false, width: 200 });

  const [bottomDrawerVisibility, setBottomDrawerVisibility] =
    useState<UiElement>({ show: true, height: 200 });

  const [selectedProjectVisibility, setSelectedProjectVisibility] =
    useState<UiElement>({ show: true });

  const [mainContentAreaUi, setMainContentAreaUi] = useState<React.ReactNode[]>(
    userSettings.layout.mainContentArea
  );

  const [showNewProjectForm, setShowNewProjectForm] = useState(false);
  const [newProjectFormCancelled, setNewProjectFormCancelled] = useState(false);
  const [newProjectFormSubmitted, setNewProjectFormSubmitted] = useState(false);

  const [recordOfPrevMainContentUi, setRecordOfPrevMainContentUi] = useState<
    React.ReactNode[]
  >([]);

  const [toolbarUi, setToolbarUi] = useState<ToolbarProps>(
    userSettings.layout.toolbar
  );
  const [statusBarUi, setStatusBarUi] = useState<ToolbarProps>(
    userSettings.layout.statusBar
  );

  const leftSidebarUi: SidebarProps = userSettings.layout.leftSidebar;
  const rightSidebarUi: SidebarProps = userSettings.layout.rightSidebar;
  const bottomDrawerUi: BottomDrawerProps = userSettings.layout.bottomDrawer;

  useEffect(() => {
    if (showNewProjectForm) {
      setRecordOfPrevMainContentUi(mainContentAreaUi);
      setSelectedProjectVisibility({ show: false });
      setMainContentAreaUi([<NewProjectWizard key="new-project-form" />]);
    } else {
      setMainContentAreaUi((prev) => {
        return prev.filter(
          (item) =>
            !(React.isValidElement(item) && item.type === NewProjectWizard)
        );
      });
    }
  }, [showNewProjectForm]);

  useEffect(() => {
    if (newProjectFormCancelled) {
      setSelectedProjectVisibility({ show: true });
      setMainContentAreaUi(recordOfPrevMainContentUi);
      setShowNewProjectForm(false);
      setNewProjectFormSubmitted(false);
      setNewProjectFormCancelled(false);
    }
  }, [newProjectFormCancelled]);

  useEffect(() => {
    if (newProjectFormSubmitted) {
      setSelectedProjectVisibility({ show: true });
      setShowNewProjectForm(false);
      setNewProjectFormCancelled(false);
      setNewProjectFormSubmitted(false);
    }
  }, [newProjectFormSubmitted]);

  useEffect(() => {
    setMainContentAreaUi((prev) => {
      if (selectedProjectVisibility.show) {
        const isAlreadyPresent = prev.some(
          (item) =>
            React.isValidElement(item) && item.type === SelectedProjectOverview
        );
        // If not present, add it
        if (!isAlreadyPresent) {
          return [
            ...prev,
            <SelectedProjectOverview key="selected-project-overview" />,
          ];
        }
      } else {
        // If not visible, remove it
        return prev.filter(
          (item) =>
            !(
              React.isValidElement(item) &&
              item.type === SelectedProjectOverview
            )
        );
      }
      return prev;
    });
  }, [selectedProjectVisibility.show]);

  useEffect(() => {
    console.log("Selected Project Ideas: ", selectedProjectIdeas);

    setMainContentAreaUi((prev) => {
      let newContentAreaUi = [...prev];

      // Remove SelectedIdea components not in selectedProjectIdeas
      newContentAreaUi = newContentAreaUi.filter((item) => {
        if (React.isValidElement(item) && item.type === SelectedIdea) {
          const isPresent = selectedProjectIdeas.some(
            (idea) => idea.id === item.key
          );
          return isPresent;
        }
        return true;
      });

      // Add SelectedIdea components from selectedProjectIdeas if not already present
      selectedProjectIdeas.forEach((idea) => {
        if (idea.id === undefined) {
          console.log("Selected idea id is undefined");
          return;
        }

        const isAlreadyPresent = newContentAreaUi.some(
          (item) =>
            React.isValidElement(item) &&
            item.type === SelectedIdea &&
            item.key === idea.id
        );

        if (!isAlreadyPresent) {
          console.log("Adding selected idea to main content area");
          newContentAreaUi.push(
            <SelectedIdea key={idea.id} projectIdea={idea} />
          );
        }
      });

      return newContentAreaUi;
    });
  }, [selectedProjectIdeas]);

  useEffect(() => {
    setSelectedProjectIdeas([]);
    setMainContentAreaUi((prev) => {
      return prev.filter(
        (item) => !(React.isValidElement(item) && item.type === SelectedIdea)
      );
    });
    setToolbarUi((prev) => {
      return {
        ...prev,
        center: selectedProject.project.title,
      };
    });
  }, [selectedProject.project.dirPath]);

  const addNewProjectIdeaToMainContentArea = () => {
    setMainContentAreaUi((prev) => {
      return [...prev, <NewProjectIdea />];
    });
  };

  const removeNewProjectIdeaFromMainContentArea = () => {
    setMainContentAreaUi((prev) => {
      return prev.filter(
        (item) =>
          !(React.isValidElement(item) && item.type === NewProjectIdea)
      );
    });
  }

  return (
    <UiLayoutContext.Provider
      value={{
        toolbarVisibility,
        statusBarVisibility,
        leftSidebarVisibility,
        rightSidebarVisibility,
        bottomDrawerVisibility,
        selectedProjectVisibility,
        toolbarUi,
        statusBarUi,
        leftSidebarUi,
        rightSidebarUi,
        bottomDrawerUi,
        mainContentAreaUi,
        setToolbarVisibility,
        setStatusBarVisibility,
        setLeftSidebarVisibility,
        setRightSidebarVisibility,
        setBottomDrawerVisibility,
        setSelectedProjectVisibility,
        setShowNewProjectForm,
        setNewProjectFormCancelled,
        setNewProjectFormSubmitted,
        setMainContentAreaUi,
        addNewProjectIdeaToMainContentArea,
        removeNewProjectIdeaFromMainContentArea
      }}
    >
      {children}
    </UiLayoutContext.Provider>
  );
};

// Create a custom hook to consume the context
const useUiLayoutContext = () => {
  const context = useContext(UiLayoutContext);
  if (!context) {
    throw new Error(
      "useUiLayoutContext must be used within a UiLayoutProvider"
    );
  }
  return context;
};

export { UiLayoutProvider, useUiLayoutContext };
