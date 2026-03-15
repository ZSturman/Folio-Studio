import {
  readTextFile,
  readDir,
  writeTextFile,
  exists,
  FileEntry,
} from "@tauri-apps/api/fs";
import { appDataDir, sep } from "@tauri-apps/api/path";
import { invoke } from "@tauri-apps/api/tauri";

interface SnapshotFile {
  name: string;
  type: "file" | "directory";
  modified: number; // Include modified date
}

export const getSnapshotPath = async (
  projectSafeTitle: string,
  includeFileName: boolean = false
): Promise<string> => {
  const appDataPath = await appDataDir();
  const basePath = `${appDataPath}projects${sep}${projectSafeTitle}${sep}snapshots${sep}`;
  if (includeFileName) {
    return `${basePath}${new Date().getTime().toString()}.json`;
  } else {
    return basePath;
  }
};

export async function createSnapshot(
  projectData: ProjectData
): Promise<SnapshotFile[]> {
  if (projectData.extraInfo.userGenerated === false) {
    return [];
  }

  const snapshot: SnapshotFile[] = [];
  const entries = await readDir(projectData.dirPath, { recursive: true });

  for (const entry of entries) {
    // Skip dot files and directories
    if (entry.name?.startsWith(".")) {
      continue;
    }

    const fileMetadata = (await invoke("get_file_metadata", {
      path: entry.path,
    })) as { modified: number }; // Get file metadata

    const file: SnapshotFile = {
      name: entry.name ?? "",
      type: entry.children ? "directory" : "file",
      modified: fileMetadata.modified, // Get the modified date
    };
    snapshot.push(file); // Add file to snapshot array
  }

  return snapshot;
}

export function compareSnapshots(
  oldSnapshot: SnapshotFile[],
  newSnapshot: SnapshotFile[]
): { type: string; file: SnapshotFile }[] {
  const changes: { type: string; file: SnapshotFile }[] = [];
  const oldFiles = oldSnapshot.reduce(
    (acc: Record<string, SnapshotFile>, file) => {
      acc[file.name] = file;
      return acc;
    },
    {}
  );

  newSnapshot.forEach((file) => {
    const oldFile = oldFiles[file.name];
    if (!oldFile) {
      changes.push({ type: "added", file });
    } else if (oldFile.modified !== file.modified) {
      changes.push({ type: "modified", file });
    }
    delete oldFiles[file.name];
  });

  Object.values(oldFiles).forEach((file) => {
    changes.push({ type: "deleted", file });
  });

  return changes;
}
export async function compareProjectSnapshot(
  projectData: ProjectData
): Promise<{ type: string; file: SnapshotFile }[]> {
  try {
    const snapshotFilesPath = await getSnapshotPath(
      projectData.safeTitle,
      false
    );
    const snapshotFilesPathExists = await checkSnapshotPathExists(
      snapshotFilesPath
    );

    if (!snapshotFilesPathExists) {
      await createAndSaveNewSnapshot(projectData);
      return [];
    }

    const snapshotFiles = await getSnapshotFiles(snapshotFilesPath);
    const mostRecentFile = getMostRecentSnapshotFile(snapshotFiles);
    const oldSnapshotPath = `${snapshotFilesPath}${sep}${mostRecentFile.name}`;
    const oldSnapshot = await readAndParseOldSnapshot(oldSnapshotPath);

    const newSnapshot = await createSnapshot(projectData);
    const changes = compareSnapshots(oldSnapshot, newSnapshot);

    return changes;
  } catch (error) {
    console.error("Error comparing snapshots:", error);
    return [];
  }
}

async function checkSnapshotPathExists(
  snapshotFilesPath: string
): Promise<boolean> {
  try {
    return await exists(snapshotFilesPath);
  } catch (error) {
    console.error("Error checking if snapshot path exists:", error);
    throw error;
  }
}

async function createAndSaveNewSnapshot(
  projectData: ProjectData
): Promise<void> {
  if (projectData.extraInfo.userGenerated === false) {
    return;
  }

  try {
    const newSnapshot = await createSnapshot(projectData);

    const newSnapshotPath = await getSnapshotPath(projectData.safeTitle, true);

    await writeTextFile(newSnapshotPath, JSON.stringify(newSnapshot, null, 2));
  } catch (error) {
    console.error("Error creating new snapshot:", error);
    throw error;
  }
}

async function getSnapshotFiles(
  snapshotFilesPath: string
): Promise<FileEntry[]> {
  try {
    return await readDir(snapshotFilesPath);
  } catch (error: any) {
    if (error.message.includes("No such file or directory")) {
      throw new Error("Snapshot directory not found");
    } else {
      console.error("Error reading snapshot directory:", error);
      throw error;
    }
  }
}

function getMostRecentSnapshotFile(snapshotFiles: FileEntry[]): FileEntry {
  return snapshotFiles.sort((a, b) => {
    if (a.name && b.name) {
      return a.name.localeCompare(b.name);
    }
    return 0;
  })[snapshotFiles.length - 1];
}

async function readAndParseOldSnapshot(
  oldSnapshotPath: string
): Promise<SnapshotFile[]> {
  try {
    const oldSnapshotContent = await readTextFile(oldSnapshotPath);
    return JSON.parse(oldSnapshotContent) as SnapshotFile[];
  } catch (error) {
    console.error("Error reading or parsing old snapshot file:", error);
    throw error;
  }
}
