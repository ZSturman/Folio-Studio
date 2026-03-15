import { BaseDirectory, writeTextFile } from "@tauri-apps/api/fs";

export type ActionType = 'CREATE' | 'UPDATE' | 'DELETE' | 'RENAME' | 'MOVE' | 'COPY' | 'OPEN' | 'CLOSE' | 'READ' | 'PERMISSION_CHANGE' | 'CONNECTION';

export type FileFolderMetadata = {
    name: string;
    path: string;
    size?: number;  // Size in bytes, optional for folders
    createdAt: string;  // ISO string format date
    modifiedAt?: string;  // ISO string format date, optional
    type: 'file' | 'folder';
}

export type Action = {
    id: string;  // Unique identifier for the action
    type: ActionType;
    target: FileFolderMetadata;
    timestamp: string;  // ISO string format date
    details?: Record<string, any>;  // Additional details specific to the action
}

export type ActionLog = {
    actions: Action[];
}

export const actionLog: ActionLog = { actions: [] };

export const saveActionLog = async () => {
    const logContent = JSON.stringify(actionLog, null, 2);
    await writeTextFile({ path: 'pma.json', contents: logContent }, { dir: BaseDirectory.App });
};

export const logAction = async (action: Action) => {
    actionLog.actions.push(action);
    await saveActionLog();
};