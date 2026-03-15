import os
import json
from datetime import datetime
import frontmatter
from fnmatch import fnmatch
import re

def generate_file_metadata(file_path, origin):
    return {
        "fileId": os.path.basename(file_path).split('.')[0],
        "fileName": os.path.basename(file_path),
        "filePath": file_path,
        "fileType": "programming" if origin == "vscode" else "markdown",
        "origin": origin,
        "lastModified": datetime.fromtimestamp(os.path.getmtime(file_path)).isoformat(),
        "linkedObsidianFiles": [],
        "linkedVSCodeFiles": []
    }

def load_ignore_patterns(root_dir):
    ignore_patterns = []
    ignore_files = ['.gitignore']

    for ignore_file in ignore_files:
        ignore_file_path = os.path.join(root_dir, ignore_file)
        if os.path.exists(ignore_file_path):
            with open(ignore_file_path, 'r') as f:
                patterns = [line.strip() for line in f.readlines() if line.strip() and not line.startswith('#')]
                ignore_patterns.extend(patterns)

    return ignore_patterns

def should_ignore(item, ignore_patterns):
    for pattern in ignore_patterns:
        if fnmatch(item, pattern) or fnmatch(os.path.basename(item), pattern):
            return True
    return False

def build_filtered_directory_tree(root_dir):
    ignore_patterns = load_ignore_patterns(root_dir)
    tree = {"name": os.path.basename(root_dir), "type": "directory", "children": []}
    
    for item in os.listdir(root_dir):
        item_path = os.path.join(root_dir, item)
        if should_ignore(item_path, ignore_patterns):
            continue
        if os.path.isdir(item_path):
            if item not in ["__pycache__", "venv", ".git"]:
                tree["children"].append(build_filtered_directory_tree(item_path))
        else:
            if item.endswith(('.py', '.md', '.txt', '.json', '.yml', '.yaml')):
                tree["children"].append({"name": item, "type": "file", "fileId": os.path.basename(item).split('.')[0]})
    return tree

def fetch_embedded_content(url):
    try:
        response = requests.get(url)
        if response.status_code == 200:
            return response.text
    except requests.RequestException as e:
        print(f"Error fetching {url}: {e}")
    return None

def replace_embedded_links(content):
    pattern = re.compile(r'\[.*?\]\((http[s]?://.*?)\)')
    matches = pattern.findall(content)
    
    for match in matches:
        fetched_content = fetch_embedded_content(match)
        if fetched_content:
            content = content.replace(f'({match})', f'({match})\n\n{fetched_content}')
    
    return content

def save_markdown_file(directory_tree, file_metadata, save_path):
    markdown_content = []

    def parse_tree(node, depth=0):
        indent = '  ' * depth
        if node['type'] == 'directory':
            markdown_content.append(f"{indent}- **{node['name']}**\n")
            for child in node['children']:
                parse_tree(child, depth + 1)
        else:
            file_info = next((item for item in file_metadata if item["fileId"] == node["fileId"]), {})
            file_path = file_info.get('filePath')
            if file_path and file_path.endswith('.md'):
                with open(file_path, 'r') as f:
                    file_content = f.read()
                    file_content = replace_embedded_links(file_content)
                markdown_content.append(f"{indent}- {node['name']} (Last Modified: {file_info.get('lastModified', 'N/A')})\n\n{file_content}\n")
            else:
                markdown_content.append(f"{indent}- {node['name']} (Last Modified: {file_info.get('lastModified', 'N/A')})\n")
    
    parse_tree(directory_tree)

    with open(save_path, 'w') as f:
        f.write("".join(markdown_content))

def find_pma_keys_in_obsidian_files(obsidian_dir):
    for root, _, files in os.walk(obsidian_dir):
        for file in files:
            if file.endswith('.md'):
                file_path = os.path.join(root, file)
                with open(file_path, 'r') as f:
                    post = frontmatter.load(f)
                    pma_keys = [key for key in post.keys() if key.startswith('pma')]
                    if pma_keys:
                        print(f"File: {file}")
                        for key in pma_keys:
                            print(f"  Key: {key}, Value: {post[key]}")

def read_obsidian_files(obsidian_dir):
    files_to_sync = []
    for root, _, files in os.walk(obsidian_dir):
        for file in files:
            if file.endswith('.md'):
                file_path = os.path.join(root, file)
                with open(file_path, 'r') as f:
                    post = frontmatter.load(f)
                    if post.get('syncToVSCode'):
                        files_to_sync.append({
                            "file_path": file_path,
                            "syncType": post.get('syncType')
                        })
    return files_to_sync

def update_vscode_files(vscode_dir, files_to_sync):
    todo_content = []
    readme_content = []
    
    for file_info in files_to_sync:
        with open(file_info['file_path'], 'r') as f:
            content = f.read()
            if file_info['syncType'] == 'todo':
                todo_content.append(content)
            elif file_info['syncType'] == 'readme':
                readme_content.append(content)

    # Create or update README.md
    readme_path = os.path.join(vscode_dir, 'README2.md')
    with open(readme_path, 'w') as f:
        f.write("\n".join(readme_content))

    # Create or update TODO.md
    todo_path = os.path.join(vscode_dir, 'TODO.md')
    with open(todo_path, 'w') as f:
        f.write("\n".join(todo_content))

def main():
    sample_root = os.environ.get("CONNECTION_TEST_SAMPLE_ROOT", os.path.join(os.getcwd(), "sample-data"))
    vscode_dir = os.environ.get("CONNECTION_TEST_VSCODE_DIR", os.path.join(sample_root, "VSCodeFolder"))
    obsidian_dir = os.environ.get("CONNECTION_TEST_OBSIDIAN_DIR", os.path.join(sample_root, "ObsidianFolder"))

    project = {
        "projectId": "project_001",
        "projectName": "ExampleProject",
        "vscodeDirectory": vscode_dir,
        "obsidianDirectory": obsidian_dir,
        "files": [],
        "directoryTree": {}
    }

    # Generate file metadata
    for root, _, files in os.walk(project["vscodeDirectory"]):
        for file in files:
            project["files"].append(generate_file_metadata(os.path.join(root, file), "vscode"))

    for root, _, files in os.walk(project["obsidianDirectory"]):
        for file in files:
            project["files"].append(generate_file_metadata(os.path.join(root, file), "obsidian"))

    # Build filtered directory tree
    project["directoryTree"] = build_filtered_directory_tree(project["vscodeDirectory"])

    # Save directory tree and file metadata as markdown to Obsidian directory
    save_markdown_file(
        project["directoryTree"], 
        project["files"], 
        os.path.join(obsidian_dir, 'project_directory_tree.md')
    )

    # Save project data to appDataDir
    with open('appDataDir.json', 'w') as f:
        json.dump({"projects": [project]}, f, indent=4)

    # Find and print PMA keys in Obsidian files
    find_pma_keys_in_obsidian_files(obsidian_dir)
    
    files_to_sync = read_obsidian_files(obsidian_dir)
    update_vscode_files(vscode_dir, files_to_sync)
    print(f"Synced {len(files_to_sync)} files from Obsidian to VSCode.")



if __name__ == "__main__":
    main()
