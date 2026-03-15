import ProjectIdeas from "./components/ProjectIdeas";
import ProjectFiles from "./components/ProjectFiles";
import ProjectsList from "./components/ProjectsList";
import SelectedProjectOverview from "./components/SelectedProjectOverview";
import SnapshotDetails from "./components/SnapshotDetails";
import UnusedAndToDos from "./components/UnusedAndToDos";
import {
  BottomDrawerToggleButton,
  LeftSidebarToggleButton,
  NewIdeaButton,
  NewProjectButton,
  RightSidebarToggleButton,
} from "./layoutComponents/ButtonsLibrary";

export const defaultUserSettings: UserSettings = {
  layout: {
    toolbar: {
      left: [
        {
          value: "newProject",
          type: "button",
          component: <NewProjectButton />,
        },
        {
          value: "newIdea",
          type: "button",
          component: <NewIdeaButton />,
        }
      ],
      center: "Project Management App",
      right: [
                {
          value: "toggleLeftSidebar",
          type: "button",
          component: <LeftSidebarToggleButton />,
        },
        {
          value: "toggleBottomDrawer",
          type: "button",
          component: <BottomDrawerToggleButton />,
        },
        {
          value: "toggleRightSidebar",
          type: "button",
          component: <RightSidebarToggleButton />,
        },


      ],
    },
    statusBar: {
      left: [],
      center: "",
      right: [
        {
          value: "toggleRightSidebar",
          type: "button",
          component: <RightSidebarToggleButton />,
        },
        {
          value: "toggleBottomDrawer",
          type: "button",
          component: <BottomDrawerToggleButton />,
        },
        {
          value: "toggleLeftSidebar",
          type: "button",
          component: <LeftSidebarToggleButton />,
        },
      ],
    },
    bottomDrawer: {
      tabs: [
        { header: "Queue", icon: "📋", component: "Queue" },
        { header: "Calendar", icon: "📅", component: "Calendar" },
        { header: "Notes", icon: "📝", component: "Notes" },
        { header: "To Do", icon: "📌", component: "ToDo" },
        { header: "Unused", icon: "📦", component: <UnusedAndToDos /> },
        { header: "Snapshots", icon: "📸", component: <SnapshotDetails /> },
      ],
    },
    leftSidebar: {
      stack: true,
      components: [
        { header: "Ideas", icon: "💡", component: <ProjectIdeas /> },
        { header: "Files", icon: "📄", component: <ProjectFiles /> },
      ],
    },
    rightSidebar: {
      stack: true,
      components: [
        { header: "Projects", icon: "📁", component: <ProjectsList /> }
        
      ],
    },
    mainContentArea: [<SelectedProjectOverview />],
  },
};
