type FormQuestions = {
  questions: FormQuestion[];
};

type FormQuestion = {
  label: string;
  value: string;
  answers: FormAnswer[];
  questions?: FormQuestion[];
};

type FormAnswer = {
  label: string;
  value: string;
  actions?: FormActions[];
  questions?: FormQuestion[];
};

type FormActions = {
  create?: string[];
};

type UserInputNewProject = {
  title: string;
  extraInfo: ExtraProjectInfo;
};

type ProjectData = {
  id: string;
  title: string;
  safeTitle: string;
  dirPath: string;
  type: string;
  medium: string;
  createdAt: number;
  modifiedAt: number;
  lastSelected: number;
  extraInfo: ExtraProjectInfo;
  files: ProjectFile[];
  ideas: ProjectIdea[];
  deletedIdeas: ProjectIdea[];
};

type ExtraProjectInfo = {
  [key: string]: string | boolean | array | object | number;
};

type ProjectFile = {
  id: string;
  fileName: string;
  filePath: string;
  fileType: string;
  fileExtension: string;
  contents?: string;
  size?: number;
  createdAt?: number;
  modifiedAt?: number;
};

type SnapshotFile = {
  name: string;
  type: "file" | "directory";
  modified: number;
};

type UserInputProjectIdea = {
  type: string;
  tags: string[];
  priority: number;
  status: string;
  content: string;
  extraInfo: ExtraProjectInfo;
};

type ProjectIdea = UserInputProjectIdea & {
  id: string;
  title: string;
  connections: ProjectIdeaConnection[];
  createdAt: number;
  modifiedAt: number;
  projectLocation: string | null;
  fileLocation: string | null;
};

type ProjectIdeaConnection = {
  id: string;
  type: string;
  ideaId: string;
  createdAt: number;
  modifiedAt: number;
};

type ToolbarProps = {
  left: ToolbarButton[];
  center: string;
  right: ToolbarButton[];
};

type ToolbarButton = {
  value: string;
  type: string;
  component: React.ReactNode;
};

type BottomDrawerProps = {
  tabs: {
    header: string;
    icon: string;
    component: React.ReactNode;
  }[];
};

type SidebarProps = {
  stack: boolean;
  components: {
    header: string;
    icon: string;
    component: React.ReactNode;
  }[];
};

type UiElement = {
  show: boolean;
  height?: number;
  width?: number;
};

type UserSettings = {
  layout: {
    toolbar: ToolbarProps;
    statusBar: ToolbarProps;
    bottomDrawer: BottomDrawerProps;
    leftSidebar: SidebarProps;
    rightSidebar: SidebarProps;
    mainContentArea: React.ReactNode[];
  };
};
