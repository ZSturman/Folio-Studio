import { useState, useEffect } from "react";
import { compareProjectSnapshot } from "../utils";
import { useProjectsContext } from "../context/ProjectsContext";


interface SnapshotDetailsProps {
}

const SnapshotDetails: React.FC<SnapshotDetailsProps> = () => {
  const { selectedProject } = useProjectsContext();
  const [snapshot, setSnapshot] = useState<
    { type: string; file: SnapshotFile }[] | null
  >(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchSnapshot = async () => {
      const snapshotData = await compareProjectSnapshot(selectedProject.project);
      setSnapshot(snapshotData);
      setLoading(false);
    };

    fetchSnapshot();
  }, [selectedProject.project]);

  if (loading) {
    return <p>Loading snapshot details...</p>;
  }

  if (!snapshot) {
    return <p>Error fetching snapshot details.</p>;
  }

  if (snapshot.length === 0) {
    return <p>No snapshot data available for this project.</p>;
  }

  return (
    <div>
      <h3>Snapshot Details</h3>
      <ul>
        {snapshot.map((file, index) => (
          <li key={index}>
            <p>Name: {file.file.name}</p>
            <p>Type: {file.type}</p>
            <p>Modified: {new Date(file.file.modified * 1000).toLocaleString()}</p>
          </li>
        ))}
      </ul>
    </div>
  );
};

export default SnapshotDetails;
