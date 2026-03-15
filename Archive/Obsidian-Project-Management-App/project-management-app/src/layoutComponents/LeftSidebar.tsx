import { useUiLayoutContext } from "../context/UiContext";

const LeftSidebar = () => {
  const {
    leftSidebarUi,
    leftSidebarVisibility
  } = useUiLayoutContext();

  if (leftSidebarUi.stack) {
    return (
      <div className="flex flex-col" style={{ maxWidth: leftSidebarVisibility.width}} >
        {leftSidebarUi.components.map((component, index) => (
          <div key={index} className="p-2">
            <div className="flex flex-row items-center gap-2">
              <div>{component.icon}</div>
              <div>{component.header}</div>
            </div>
              {component.component}
            
              
          </div>
        ))}
      </div>
    );
  } else {
    return (
      <div className="flex flex-row w-full" style={{ maxWidth: leftSidebarVisibility.width}}>
        {leftSidebarUi.components.map((component, index) => (
          <div key={index} className="p-2">
            <div className="flex flex-col items-center gap-2">
              <div>{component.icon}</div>
              <div>{component.header}</div>
            </div>
            <div className="bg-slate-900">
              
            {component.component}
            </div>
          </div>
        ))}
      </div>
    );
  }
};

export default LeftSidebar;
