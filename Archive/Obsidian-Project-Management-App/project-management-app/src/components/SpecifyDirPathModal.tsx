type SpecifyDirPathModalProps = {
  handleDeleteProject: (project: ProjectData) => void;
  handleSpecifyNewPath: () => void;
  selectedProject: ProjectData;
};

const SpecifyDirPathModal = ({
  handleDeleteProject,
  handleSpecifyNewPath,
  selectedProject,
}: SpecifyDirPathModalProps) => {
  return (
    <div>
      <p>Please specify the new path of the project directory:</p>

      <div className="flex flex-row justify-evenly mt-10">
        <button onClick={handleSpecifyNewPath}>Specify Path</button>
        <button onClick={() => handleDeleteProject(selectedProject)}>
          Remove Project
        </button>
      </div>
    </div>
  );
};

export default SpecifyDirPathModal;
