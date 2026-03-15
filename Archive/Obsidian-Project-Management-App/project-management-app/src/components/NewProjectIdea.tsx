import { useState } from "react";
import { useIdeaContext } from "../context/IdeasContext";
import { useUiLayoutContext } from "../context/UiContext";

const NewProjectIdea = () => {
  const { addNewIdeaToProject } = useIdeaContext();
  const { removeNewProjectIdeaFromMainContentArea } = useUiLayoutContext();

  const [newProjectIdea, setNewProjectIdeas] = useState<UserInputProjectIdea>({
    type: "",
    tags: [],
    priority: 0,
    status: "",
    content: "",
    extraInfo: {
      description: "",
      extra: "",
    },
  });

  const handleNewProjectIdea = () => {
    addNewIdeaToProject(newProjectIdea);
    setNewProjectIdeas({
      type: "",
      tags: [],
      priority: 0,
      status: "",
      content: "",
      extraInfo: {
        description: "",
        extra: "",
      },
    });
    removeNewProjectIdeaFromMainContentArea();

    
  };

  return (
    <div className="max-w-xl mx-auto px-4 py-8 border-[1px] rounded-md shadow-md text-zinc-200">
      <div className="flex flex-col gap-2">
      <textarea
          className="text-sm text-gray-200 bg-zinc-800 border-[1px] rounded-md p-1 w-full"
          rows={10}
          placeholder="Content"
          value={newProjectIdea.content}
          onChange={(e) =>
            setNewProjectIdeas({ ...newProjectIdea, content: e.target.value })
          }
        />
        <input
          type="text"
          className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
          placeholder="Tags (comma separated)"
          value={newProjectIdea.tags.join(", ")}
          onChange={(e) =>
            setNewProjectIdeas({ ...newProjectIdea, tags: e.target.value.split(", ") })
          }
        />
        <input
          type="number"
          className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
          placeholder="Priority"
          value={newProjectIdea.priority}
          onChange={(e) =>
            setNewProjectIdeas({ ...newProjectIdea, priority: parseInt(e.target.value) })
          }
        />
        <input
          type="text"
          className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
          placeholder="Status"
          value={newProjectIdea.status}
          onChange={(e) =>
            setNewProjectIdeas({ ...newProjectIdea, status: e.target.value })
          }
        />
        <button
          className="bg-zinc-700 text-zinc-200 px-2 py-1 rounded-lg w-full border-[1px] mt-2"
          onClick={handleNewProjectIdea}
        >
          Add
        </button>
      </div>
    </div>
  );
};

export default NewProjectIdea;
