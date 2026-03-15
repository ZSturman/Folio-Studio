import { useProjectsContext } from "../context/ProjectsContext"


const ProjectFiles = () => {

    const { selectedProject } = useProjectsContext()

    if (selectedProject.projectFiles.length === 0) {
        return 
    }

    return (
        <div>
            <h3>Files:</h3>
            <ul>
                {selectedProject.projectFiles.map((file, index) => (
                    <li key={index}>
                        <p>File Name: {file.fileName}</p>
                        <p>File Path: {file.filePath}</p>
                        <p>File Type: {file.fileType}</p>
                        <p>File Extension: {file.fileExtension}</p>
                        {file.createdAt && (
                            <p>Created At: {new Date(file.createdAt).toLocaleString()}</p>
                        )}

                        {file.modifiedAt && (
                            <p>Modified At: {new Date(file.modifiedAt).toLocaleString()}</p>
                        )}
                        <pre>Contents: {file.contents}</pre>
                    </li>
                ))}
            </ul>
        </div>
    )
}

export default ProjectFiles