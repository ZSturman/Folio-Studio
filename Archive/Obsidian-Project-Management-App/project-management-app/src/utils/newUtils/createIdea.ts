import jsYaml from "js-yaml";
import { sanitizeString } from "./basicUtils";
import { v4 as uuidv4 } from "uuid";
import { BaseDirectory, exists, readTextFile, writeTextFile } from "@tauri-apps/api/fs";
import { Action } from "./actionLog";
import { ensureDirectoryExists, jsonFilePath } from "../pmaDataUtils";
import { sep } from "@tauri-apps/api/path";

type Idea = {
    title?: string;
    content: string;
    type: string;
    tags: string[];
};

type PmaIdeaFrontmatter = {
    pmaId: string;
    pmaTitle: string;
    pmaSanitizedTitle: string;
    pmaType: string;
    pmaTags: string[];
};

const formatNewIdeaForSaving = (idea: Idea): {fileName: string, markdownContent: string} => {
    const unsanitizedTitle = idea.title ? idea.title : idea.content.slice(0, 20);
    const sanitizedTitle = sanitizeString(unsanitizedTitle);

    const ideaFrontmatterObj = prefixKeysWithPma({
        id: uuidv4(),
        title: unsanitizedTitle,
        sanitizedTitle,
        type: idea.type,
        tags: idea.tags
    });

    const frontMatter = generateFrontmatter(ideaFrontmatterObj);
    const markdownContent = generateMarkdownContent(frontMatter, idea.content);

    return {fileName: `${sanitizedTitle}.md`, markdownContent};
};

const generateFrontmatter = (ideaFrontmatterObj: PmaIdeaFrontmatter): string => {
    return jsYaml.dump(ideaFrontmatterObj);
};

const generateMarkdownContent = (frontMatter: string, content: string): string => {
    return `---
${frontMatter}---\n\n
${content}`;
};

const prefixKeysWithPma = (obj: { [key: string]: any }): PmaIdeaFrontmatter => {
    const newObj: { [key: string]: any } = {};
    for (const key in obj) {
        newObj[`pma${key.charAt(0).toUpperCase() + key.slice(1)}`] = obj[key];
    }
    return newObj as PmaIdeaFrontmatter;
};


const writeIdeaToSavePaths = async (idea: Idea, savePaths: string[]) => {
    const {fileName, markdownContent} = formatNewIdeaForSaving(idea);
    savePaths.forEach(async (path) => {
        try {
            await ensureDirectoryExists(path);
        } catch (error) {
            console.error("Error creating directory", error);
        }

        let fullPath = `${path}${sep}${fileName}`;
        try {

            let fileExists = await exists(fullPath);
            
            // Check if the file exists and append a number to make a unique name
            let counter = 1;
            while (fileExists) {
                const newFileNameWithNumber = `${fileName}_${counter}`;
                fullPath = `${path}${sep}${newFileNameWithNumber}`;
                fileExists = await exists(fullPath);
                counter++;
            }
            
            await writeTextFile(fullPath, markdownContent);
        } catch (error) {
            console.error("Error writing idea to file", error)
        }
    });
}

const updatePmaDocument = async (projectId: string, idea: ProjectIdea) => {
    // Get the project data from pma.json
    const jsonFile = await jsonFilePath();
    // Find the project with the matching id
    const projectData = await readTextFile(jsonFile);
    const projects = JSON.parse(projectData) as ProjectData[];
    const project = projects.find(project => project.id === projectId);
    if (!project) {
        console.error("Project not found");
        return;
    }
    // Add the idea to the project's ideas array
    project.ideas.push(idea);
    // Write the updated project data back to pma.json
    await writeTextFile(jsonFile, JSON.stringify(projects, null, 2));
}