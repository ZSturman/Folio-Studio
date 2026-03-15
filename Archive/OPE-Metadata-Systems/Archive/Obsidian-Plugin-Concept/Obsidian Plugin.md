### Create new project from app:
- Use Form Wizard to create project
- Create `.entryPoint.json` from wizard data
	- If `linkObsidian: true` then make sure an Obsidian vault is selected from the file system and make sure the Plugin is installed
	- `controlOptions` = `ObsToProj-Ask`, `ObsToProj-Approved`, `ProjToObs-Ask`, `ProjToObs-Approved`, `BiDirectional`, `AlwaysAsk`
		- The control options are for if Obsidian is updated and ObsToProj is on then the updates to the proj will be reflected in the Project app and vise versa

### Obsidian Plugin:
- Select project directory (like templates)
- Each folder will be given an`EntryPoint.md`
- To generate the project the key `generate` must be `true`
#### When you open the ProjectApp:
- The ProjectApp will check the Obsidian vault it has, look at the designated folder then look for any files that have `entryPoint: true`
- If so and the project isn't created yet, the project will be added to the `projectAppConfig.json`. 
- If `generate=true` the project will be created and `.entryPoint.json` is created. Have `entryPoint.json` have the same settings as the `YAML`. 
- If the `controlOption` allows for Obsidian to update ProjectApp  then set an observer to watch the md files in Obsidian vault for changes.
- Make sure the `entryPoint.json` also has `TODOs` and `REQUIREMENTS` as well as paths to the actual project files like `.ts, .py, .pages, .keynote, etc.`
- Have those files be watched then when those change have the ProjectApp update and have the ProjectApp update Obsidian if it's allowed. 


  
---

entryPoint: true

generate: true

type: application

lookFor: README

bidirectionalUpdates: true

---