import LeftSidebar from "./LeftSidebar";
import RightSidebar from "./RightSidebar";
import StatusBar from "./StatusBar";
import Toolbar from "./Toolbar";
import BottomDrawer from "./ExpandableBottom";
import { useUiLayoutContext } from "../context/UiContext";

type AppLayoutProps = {};

const AppLayout = ({}: AppLayoutProps) => {
  const {
    toolbarVisibility,
    statusBarVisibility,
    leftSidebarVisibility,
    rightSidebarVisibility,
    bottomDrawerVisibility,
    mainContentAreaUi,
  } = useUiLayoutContext();
  

  return (
    <div className="w-screen h-screen overflow-hidden ">
      <div className="fixed top-0 w-full z-40 bg-zinc-800 text-slate-200 border-b-[1px] border-zinc-400">
        <div
          className="py-2 px-4"
          style={{ height: `${toolbarVisibility.height}px` }}
        >
          <Toolbar />
        </div>
      </div>
      <div className="fixed bottom-0 w-full bg-zinc-900 text-slate-300 text-center z-50">
        <div style={{ height: `${statusBarVisibility.height}px` }}>
          <StatusBar />
        </div>
      </div>

      {leftSidebarVisibility.show && (
        <div
          className="fixed left-0 top-0 z-20 h-full overflow-auto bg-zinc-800 text-zinc-200 border-r-[1px] border-zinc-400"
          style={{
            paddingTop: `${toolbarVisibility.height}px`,
            paddingBottom: `${statusBarVisibility.height}px`,
            minWidth: `${leftSidebarVisibility.width}px`,
          }}
        >
          <LeftSidebar />
        </div>
      )}

      {rightSidebarVisibility.show && (
        <div
          className="fixed right-0 top-0 z-20 h-full overflow-auto bg-zinc-800 border-l-[1px] border-zinc-400 text-zinc-200"
          style={{
            paddingTop: `${toolbarVisibility.height}px`,
            paddingBottom: `${statusBarVisibility.height}px`,
            minWidth: `${rightSidebarVisibility.width}px`,
          }}
        >
          <RightSidebar />
        </div>
      )}

      {bottomDrawerVisibility.show && (
        <div className="fixed bottom-0 w-full z-10">
          <div
            className="border-t-[1px] bg-zinc-800 text-zinc-200 border-zinc-400"
            style={{
              paddingBottom: `${statusBarVisibility.height}px`,
              paddingLeft: leftSidebarVisibility.show
                ? `${leftSidebarVisibility.width}px`
                : "0px",
              paddingRight: rightSidebarVisibility.show
                ? `${rightSidebarVisibility.width}px`
                : "0px",
              height: `${bottomDrawerVisibility.height}px`,
            }}
          >
            <BottomDrawer />
          </div>
        </div>
      )}

      <div className="flex items-stretch h-full w-full overflow-hidden">
        <div
          className="flex-1 min-w-0 overflow-auto bg-zinc-700 text-zinc-200 border-zinc-400"
          style={{
            paddingTop: `${toolbarVisibility.height}px`,
            paddingBottom: `${
              (bottomDrawerVisibility.show
                ? bottomDrawerVisibility.height
                  ? bottomDrawerVisibility.height
                  : 0
                : 0) +
              (statusBarVisibility.show
                ? statusBarVisibility.height
                  ? statusBarVisibility.height
                  : 0
                : 0)
            }px`,

            paddingLeft: leftSidebarVisibility.show
              ? `${leftSidebarVisibility.width}px`
              : "0px",
            paddingRight: rightSidebarVisibility.show
              ? `${rightSidebarVisibility.width}px`
              : "0px",
          }}
        >
          {mainContentAreaUi}
        </div>
      </div>
    </div>
  );
};

export default AppLayout;
