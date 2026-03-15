import { useProjectsContext } from "../context/ProjectsContext";
import {useProjectOutputContext} from "../context/ProjectOutputContext";

const SelectedProjectOverview = () => {
  const { selectedProject } = useProjectsContext();
  const { ideas } = useProjectOutputContext();
  

  return (
    <div className="flex flex-col p-2">

      <div className="w-full text-xl">
        <h3>{selectedProject.project.title}</h3>
      </div>

      <div>
        <h4>Current Output</h4>
        <div className="flex flex-col">
          {ideas.map((idea, index) => (
            <div key={index} className="p-1">
              
              <div>{idea.content}</div>
            </div>
          ))}
        </div>

      </div>
    </div>
  );
};

export default SelectedProjectOverview;
