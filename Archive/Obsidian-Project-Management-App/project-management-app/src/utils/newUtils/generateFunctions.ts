import {
  BaseDirectory,
  writeTextFile,
  createDir,
  renameFile,
  exists,
} from "@tauri-apps/api/fs";
import { join } from "@tauri-apps/api/path";
import { v4 as uuidv4 } from "uuid";
import * as yaml from "js-yaml";
import { Action, logAction } from "./actionLog";
import { sanitizeString } from "./basicUtils";




const generateMetadata = async (
  dict: Object
): Promise<{ formattedJson: string; formattedYaml: string }> => {
  const formattedJson = JSON.stringify(dict, null, 2);
  const formattedYaml = yaml.dump(dict);
  return { formattedJson, formattedYaml };
};

const generateMarkdownFile = async (
  formattedYaml: string,
  content: string,
  title?: string
): Promise<{ fileName: string; fileContent: string }> => {
  const unsanitizedFilename = title ? title : content.slice(0, 20);
  const sanitizedFilename = sanitizeString(unsanitizedFilename) + ".md";
  const markdownContent = `---\n${formattedYaml}\n---\n\n${content}`;

  return { fileName: sanitizedFilename, fileContent: markdownContent };
};



/* 
    await writeTextFile(filePath, markdownContent, { dir: BaseDirectory.App });

    const action: Action = {
        id: uuidv4(),
        type: 'CREATE',
        target: {
            name: fileName,
            path: filePath,
            createdAt: new Date().toISOString(),
            type: 'file'
        },
        timestamp: new Date().toISOString()
    };
    await logAction(action);
     */

const generateFolder = async (path: string, projectName: string) => {
  const fullPath = await join(path);
  await createDir(fullPath, { dir: BaseDirectory.App, recursive: true });

  const action: Action = {
    id: uuidv4(),
    type: "CREATE",
    target: {
      name: projectName,
      path: fullPath,
      createdAt: new Date().toISOString(),
      type: "folder",
    },
    timestamp: new Date().toISOString(),
  };
  await logAction(action);
};

const generateYaml = async (dict: Object) => {
  const yamlContent = yaml.dump(dict);
  const filePath = await join("file.yaml");
  await writeTextFile(filePath, yamlContent, { dir: BaseDirectory.App });

  const action: Action = {
    id: uuidv4(),
    type: "CREATE",
    target: {
      name: "file.yaml",
      path: filePath,
      createdAt: new Date().toISOString(),
      type: "file",
    },
    timestamp: new Date().toISOString(),
  };
  await logAction(action);
};

const updateYaml = async (fileId: string, dict: Object) => {
  const filePath = await join(`${fileId}.yaml`);
  const yamlContent = yaml.dump(dict);
  await writeTextFile(filePath, yamlContent, { dir: BaseDirectory.App });

  const action: Action = {
    id: uuidv4(),
    type: "UPDATE",
    target: {
      name: `${fileId}.yaml`,
      path: filePath,
      createdAt: new Date().toISOString(),
      type: "file",
    },
    timestamp: new Date().toISOString(),
    details: { updatedContent: dict },
  };
  await logAction(action);
};

const updateMarkdownFile = async (fileId: string, content: string) => {
  const filePath = await join(`${fileId}.md`);
  await writeTextFile(filePath, content, { dir: BaseDirectory.App });

  const action: Action = {
    id: uuidv4(),
    type: "UPDATE",
    target: {
      name: `${fileId}.md`,
      path: filePath,
      createdAt: new Date().toISOString(),
      type: "file",
    },
    timestamp: new Date().toISOString(),
    details: { updatedContent: content },
  };
  await logAction(action);
};

const connectIdeas = async (
  ideaA: { id: string; path: string },
  ideaB: { id: string; path: string },
  connector: string
) => {
  const action: Action = {
    id: uuidv4(),
    type: "CONNECTION",
    target: {
      name: `Connection between ${ideaA.id} and ${ideaB.id}`,
      path: `${ideaA.path} <-> ${ideaB.path}`,
      createdAt: new Date().toISOString(),
      type: "file",
    },
    timestamp: new Date().toISOString(),
    details: { connector },
  };
  await logAction(action);
};
