import { useUiLayoutContext } from "../context/UiContext";

const RightSidebar = () => {
  const {
    rightSidebarUi,
    rightSidebarVisibility
  } = useUiLayoutContext();

  if (rightSidebarUi.stack) {
    return (
      <div className="flex flex-col w-full" style={{ maxWidth: rightSidebarVisibility.width}}>
        {rightSidebarUi.components.map((component, index) => (
          <div key={index} className="p-2">
            <div className="flex flex-row items-center gap-2">
              <div>{component.icon}</div>
              <div className="hidden sm:block">{component.header}</div>
            </div>
            {component.component}
          </div>
        ))}
      </div>
    );
  } else {
    return (
      <div className="flex flex-row w-full" style={{ maxWidth: rightSidebarVisibility.width}}>
        {rightSidebarUi.components.map((component, index) => (
          <div key={index} className="p-2">
            <div className="flex flex-col items-center gap-2">
              <div>{component.icon}</div>
              <div className="hidden sm:block">{component.header}</div>
            </div>
              {component.component}


          </div>
        ))}
      </div>
    );
  }
};

export default RightSidebar;
