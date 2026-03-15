"use client"

import type React from "react"

import { useState, useEffect } from "react"
import type { Project, ProjectConfiguration } from "@/lib/types"
import { initialProjects } from "@/lib/initial-data"
import { ProjectSidebar } from "@/components/project-sidebar"
import { ProjectEditor } from "@/components/project-editor"
import { ConfigurationPage } from "@/components/configuration-page"
import { Button } from "@/components/ui/button"
import { Download, RotateCcw, Save, Settings } from "lucide-react"
import { Badge } from "@/components/ui/badge"
import { extractConfigFromProjects, mergeConfigurations } from "@/lib/config-utils"

export default function Home() {
  const [projects, setProjects] = useState<Project[]>(initialProjects)
  const [originalProjects, setOriginalProjects] = useState<Project[]>(initialProjects)
  const [selectedProjectId, setSelectedProjectId] = useState<string | null>(initialProjects[0]?.id || null)
  const [hasChanges, setHasChanges] = useState(false)
  const [config, setConfig] = useState<ProjectConfiguration>(() => extractConfigFromProjects(initialProjects))
  const [showConfig, setShowConfig] = useState(false)

  const selectedProject = projects.find((p) => p.id === selectedProjectId)

  useEffect(() => {
    const changed = JSON.stringify(projects) !== JSON.stringify(originalProjects)
    setHasChanges(changed)
  }, [projects, originalProjects])

  const handleProjectUpdate = (updatedProject: Project) => {
    setProjects((prev) => prev.map((p) => (p.id === updatedProject.id ? updatedProject : p)))
  }

  const handleSave = () => {
    const dataStr = JSON.stringify(projects, null, 2)
    const dataBlob = new Blob([dataStr], { type: "application/json" })
    const url = URL.createObjectURL(dataBlob)
    const link = document.createElement("a")
    link.href = url
    link.download = "projects.json"
    link.click()
    URL.revokeObjectURL(url)

    setOriginalProjects(projects)
    setHasChanges(false)
  }

  const handleReset = () => {
    if (confirm("Are you sure you want to discard all changes?")) {
      setProjects(originalProjects)
      setHasChanges(false)
    }
  }

  const handleLoadJSON = (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (e) => {
        try {
          const json = JSON.parse(e.target?.result as string)
          const newConfig = extractConfigFromProjects(json)
          const mergedConfig = mergeConfigurations(config, newConfig)

          setProjects(json)
          setOriginalProjects(json)
          setConfig(mergedConfig)
          setHasChanges(false)
        } catch (error) {
          alert("Invalid JSON file")
        }
      }
      reader.readAsText(file)
    }
  }

  return (
    <div className="flex h-screen bg-background">
      {!showConfig && (
        <ProjectSidebar
          projects={projects}
          selectedProjectId={selectedProjectId}
          onSelectProject={setSelectedProjectId}
        />
      )}

      <div className="flex-1 flex flex-col">
        <header className="border-b bg-card px-6 py-4 flex items-center justify-between">
          <div className="flex items-center gap-4">
            <h1 className="text-2xl font-semibold">{showConfig ? "Configuration" : "Project Editor"}</h1>
            {hasChanges && (
              <Badge variant="secondary" className="bg-amber-500/10 text-amber-600 border-amber-500/20">
                Unsaved Changes
              </Badge>
            )}
          </div>

          <div className="flex items-center gap-2">
            <Button variant="outline" size="sm" onClick={() => setShowConfig(!showConfig)}>
              <Settings className="w-4 h-4 mr-2" />
              {showConfig ? "Projects" : "Config"}
            </Button>

            <label htmlFor="load-json">
              <Button variant="outline" size="sm" asChild>
                <span className="cursor-pointer">
                  <Download className="w-4 h-4 mr-2" />
                  Load JSON
                </span>
              </Button>
            </label>
            <input id="load-json" type="file" accept=".json" className="hidden" onChange={handleLoadJSON} />

            <Button variant="outline" size="sm" onClick={handleReset} disabled={!hasChanges}>
              <RotateCcw className="w-4 h-4 mr-2" />
              Reset
            </Button>

            <Button size="sm" onClick={handleSave} disabled={!hasChanges}>
              <Save className="w-4 h-4 mr-2" />
              Save JSON
            </Button>
          </div>
        </header>

        <main className="flex-1 overflow-auto">
          {showConfig ? (
            <ConfigurationPage config={config} onUpdate={setConfig} />
          ) : selectedProject ? (
            <ProjectEditor
              project={selectedProject}
              allProjects={projects}
              config={config}
              onUpdate={handleProjectUpdate}
            />
          ) : (
            <div className="flex items-center justify-center h-full text-muted-foreground">
              Select a project to edit
            </div>
          )}
        </main>
      </div>
    </div>
  )
}
