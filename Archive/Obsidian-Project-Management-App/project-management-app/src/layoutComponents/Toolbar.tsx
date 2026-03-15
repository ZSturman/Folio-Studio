import { useUiLayoutContext } from "../context/UiContext";
const Toolbar = () => {
  const {
    toolbarUi: { left, center, right },
  } = useUiLayoutContext();

  return (
    <div className="flex flex-row w-full text-zinc-200">
      <div className="flex flex-row w-1/4 gap-2" >
        {left && left.map((button, index) => (
          <div key={index} className="text-3xl">{button.component}</div>
        ))}
      </div>
      <div className="flex flex-row w-1/2 justify-center p-2">
        {center && center}
      </div>
      <div className="flex flex-row w-1/4 justify-end gap-2">
        {right && right.map((button, index) => (
          <div key={index} className="text-3xl">{button.component}</div>
        ))}

      </div>
    </div>
  );
};

export default Toolbar;
