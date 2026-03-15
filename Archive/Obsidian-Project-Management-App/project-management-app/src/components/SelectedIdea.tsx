import { useState } from "react";
import { useIdeaContext } from "../context/IdeasContext";
import { useProjectsContext } from "../context/ProjectsContext";
import { updatePmaDocument } from "../utils";

type SelectedIdeaProps = {
  projectIdea: ProjectIdea;
};

const SelectedIdea = ({ projectIdea }: SelectedIdeaProps) => {
  const [isEditing, setIsEditing] = useState(false);
  const { projects, setProjects, selectedProject, setSelectedProject } = useProjectsContext();
  const { deleteProjectIdea, selectedProjectIdeas, setSelectedProjectIdeas } = useIdeaContext();
  const [idea, setIdea] = useState<ProjectIdea>(projectIdea);

  const handleDeleteProjectIdea = () => {
    deleteProjectIdea(projectIdea);
  };

  const toggleEditing = () => {
    setIsEditing(!isEditing);
  };

  const addIdeaToPma = () => {
    const updatedIdea: ProjectIdea = {
      ...projectIdea,
      projectLocation: "output",
    };

    const updatedProject: ProjectData = {
      ...selectedProject.project,
      ideas: selectedProject.project.ideas.map((idea) =>
        idea.id === updatedIdea.id ? updatedIdea : idea
      ),
    };

    setIdea(updatedIdea);

    const updatedSelectedProjectIdeas = selectedProjectIdeas.map((idea) =>
      idea.id === updatedIdea.id ? updatedIdea : idea
    );

    setSelectedProject({
      project: updatedProject,
      projectFiles: selectedProject.projectFiles ? selectedProject.projectFiles : [],
    });

    const updatedProjects = projects.map((project) =>
      project.id === updatedProject.id ? updatedProject : project
    );

    setSelectedProjectIdeas(updatedSelectedProjectIdeas);
    updatePmaDocument(updatedProjects);
  };

  const removeFromPma = () => {
    const updatedIdea: ProjectIdea = {
      ...projectIdea,
      projectLocation: "",
    };

    const updatedProject: ProjectData = {
      ...selectedProject.project,
      ideas: selectedProject.project.ideas.map((idea) =>
        idea.id === updatedIdea.id ? updatedIdea : idea
      ),
    };

    setIdea(updatedIdea);

    const updatedSelectedProjectIdeas = selectedProjectIdeas.map((idea) =>
      idea.id === updatedIdea.id ? updatedIdea : idea
    );

    setSelectedProject({
      project: updatedProject,
      projectFiles: selectedProject.projectFiles ? selectedProject.projectFiles : [],
    });

    const updatedProjects = projects.map((project) =>
      project.id === updatedProject.id ? updatedProject : project
    );

    setSelectedProjectIdeas(updatedSelectedProjectIdeas);
    updatePmaDocument(updatedProjects);
  };

  return (
    <div className="max-w-xl max-h-full overflow-scroll border-[1px] rounded-md shadow-md text-zinc-200 p-2 m-2">
      <div className="flex flex-row w-full justify-between">
        <div>
          {idea.projectLocation ? (
            <p className="text-sm text-gray-300">
              {idea.projectLocation}
            </p>
          ) : (
            <p className="text-sm opacity-70 italic">Unused</p>
          )}
        </div>

        <div className=" flex gap-2 w-full justify-end">
          {idea.projectLocation === "output" ? (
            <button className=" text-zinc-200 px-2 py-1 " onClick={removeFromPma}>Remove from PMA</button>
          ) : (
            <button className=" text-zinc-200 px-2 py-1 " onClick={addIdeaToPma}>PMA</button>
          )}

          <button className=" text-zinc-200 px-2 py-1 ">Connect</button>
          <button
            className="bg-zinc-700 text-zinc-200 px-2 py-1 "
            onClick={toggleEditing}
          >
            {isEditing ? "Save" : "Edit"}
          </button>
          <button
            className=" text-red-500 px-2 py-1 "
            onClick={handleDeleteProjectIdea}
          >
            Delete
          </button>
        </div>
      </div>
      {isEditing ? (
        <div>
          <input
            className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
            defaultValue={idea.type}
          />
          <input
            className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
            defaultValue={idea.priority}
          />
          <input
            className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
            defaultValue={idea.status}
          />
          <div className="mt-2">
            <h3 className="text-md font-semibold text-gray-200">Content:</h3>
            <textarea
              className="text-sm text-gray-200 bg-zinc-800 border-[1px] rounded-md p-1 w-full"
              defaultValue={idea.content}
            />
          </div>
          <div className="mt-2">
            <h3 className="text-md font-semibold text-gray-200">Tags:</h3>
            <ul className="list-disc list-inside">
              {idea.tags.map((tag, index) => (
                <li key={index} className="text-sm text-gray-300">
                  <input
                    className="text-sm text-gray-300 bg-zinc-800 border-[1px] rounded-md p-1"
                    defaultValue={tag}
                  />
                </li>
              ))}
            </ul>
          </div>
        </div>
      ) : (
        <div>
          <div className="mt-2">
            <p className="text-gray-200">{idea.content}</p>

            <div>
              <div className="flex-row flex flex-wrap gap-2">
                {idea.tags.map((tag, index) => (
                  <div
                    key={index}
                    className="text-sm text-blue-400 font-semibold"
                  >
                    #{tag}
                  </div>
                ))}
              </div>
            </div>
          </div>
          <hr />
          <div>Connections:</div>
          {idea.connections.length > 0 ? (
            <div className="m-5">
              {idea.connections.map(
                (connection, index) => connection.id
              )}
            </div>
          ) : (
            <div>
              <h3>there are no connections for this idea yet</h3>
            </div>
          )}
        </div>
      )}
    </div>
  );
};

export default SelectedIdea;
