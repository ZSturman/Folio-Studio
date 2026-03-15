import { useUiLayoutContext } from "../context/UiContext";

const StatusBar = () => {
  const {
    statusBarUi: { left, center, right },
  } = useUiLayoutContext();
  
  return (
    <div className="flex flex-row w-full">
      <div className="flex flex-row w-1/4 gap-2">
        {left && left.map((button, index) => (
          <div key={index}>{button.component}</div>
        ))}
      </div>
      <div className="flex flex-row w-1/2 justify-center p-2">
        {center && center}
      </div>
      <div className="flex flex-row w-1/4 justify-end gap-2">
        {right && right.map((button, index) => (
          <div key={index}>{button.component}</div>
        ))}

      </div>
    </div>
  );
  }
  
  export default StatusBar

