import { useIdeaContext } from "../context/IdeasContext";

type ProjectIdeasProps = {};

const ProjectIdeas = ({}: ProjectIdeasProps) => {
  const {
    projectIdeas,
    selectedProjectIdeas,
    handleIdeaClick,
  } = useIdeaContext();

  return (
    <div className=" text-wrap overflow-hidden break-all">
      <div className="flex flex-col justify-evenly gap-2">
        {projectIdeas.map((idea, index) => (
          <button
            key={index}
            className={`${
              selectedProjectIdeas.some((selectedIdea) => selectedIdea.id === idea.id) ? "bg-slate-500" : ""
            } border-[1px] border-zinc-100 text-left px-1 text-wrap truncate`}
            style={{ height: '40px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}
            onClick={() => handleIdeaClick(idea)}
          >
            {idea.title}
          </button>
        ))}
      </div>
    </div>
  );
};

export default ProjectIdeas;
