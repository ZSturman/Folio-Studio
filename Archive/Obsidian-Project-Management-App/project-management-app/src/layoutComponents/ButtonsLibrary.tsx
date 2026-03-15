import React from "react";
import { useUiLayoutContext } from "../context/UiContext";
import { useProjectsContext } from "../context/ProjectsContext";
import { TbLayoutBottombar, TbLayoutBottombarFilled, TbLayoutSidebarRightFilled, TbLayoutSidebarRight, TbLayoutSidebarFilled, TbLayoutSidebar } from "react-icons/tb";

export const BottomDrawerToggleButton: React.FC = () => {
  const { bottomDrawerVisibility, setBottomDrawerVisibility } = useUiLayoutContext();

  const toggleState = () => {
    setBottomDrawerVisibility((prev) => ({ ...prev, show: !prev.show }));
  };

  return (
    <button  onClick={toggleState}>
      {bottomDrawerVisibility.show ? <TbLayoutBottombarFilled /> : <TbLayoutBottombar />}
    </button>
  );
};

export const RightSidebarToggleButton: React.FC = () => {
  const { rightSidebarVisibility, setRightSidebarVisibility } = useUiLayoutContext();

  const toggleState = () => {
    setRightSidebarVisibility((prev) => ({ ...prev, show: !prev.show }));
  };

  return (
    <button onClick={toggleState}>
      {rightSidebarVisibility.show ? <TbLayoutSidebarRightFilled /> : <TbLayoutSidebarRight />}
    </button>
  );
};

export const LeftSidebarToggleButton: React.FC = () => {
  const { leftSidebarVisibility, setLeftSidebarVisibility } = useUiLayoutContext();

  const toggleState = () => {
    setLeftSidebarVisibility((prev) => ({ ...prev, show: !prev.show }));
  };

  return (
    <button onClick={toggleState}>
      {leftSidebarVisibility.show ? <TbLayoutSidebarFilled /> : <TbLayoutSidebar />}
    </button>
  );
};


export const NewProjectButton = () => {
  const { setShowNewProjectForm } = useUiLayoutContext();

  return (
    <button onClick={()=>setShowNewProjectForm(true)}>📁</button>
  );
}

export const NewIdeaButton = () => {
  const { selectedProject } = useProjectsContext();
  const { addNewProjectIdeaToMainContentArea } = useUiLayoutContext();

  const handleNewIdea = () => {
    addNewProjectIdeaToMainContentArea()
  };

  const disabled = selectedProject.project.id === "defaultProject" ? true : false;

  return (
    <button onClick={handleNewIdea} disabled={disabled} className=" disabled:opacity-50">💡</button>
  );
}