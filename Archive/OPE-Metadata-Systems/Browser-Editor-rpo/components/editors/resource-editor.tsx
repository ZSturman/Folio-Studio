"use client"

import type { Project, Resource } from "@/lib/types"
import { Label } from "@/components/ui/label"
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { Card } from "@/components/ui/card"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Plus, Trash2, ExternalLink } from "lucide-react"
import { useState } from "react"

interface ResourcesEditorProps {
  project: Project
  allProjects: Project[]
  onUpdate: (project: Project) => void
}

export function ResourcesEditor({ project, allProjects, onUpdate }: ResourcesEditorProps) {
  const [newResource, setNewResource] = useState<Partial<Resource>>({
    type: "url:website",
    label: "",
    url: "",
  })

  const addResource = () => {
    if (newResource.label && newResource.url) {
      onUpdate({
        ...project,
        resources: [
          ...(project.resources || []),
          {
            id: crypto.randomUUID(),
            type: newResource.type || "url:website",
            label: newResource.label,
            url: newResource.url,
          },
        ],
      })
      setNewResource({ type: "url:website", label: "", url: "" })
    }
  }

  const removeResource = (index: number) => {
    onUpdate({
      ...project,
      resources: project.resources?.filter((_, i) => i !== index),
    })
  }

  const updateResource = (index: number, field: keyof Resource, value: string) => {
    const updated = [...(project.resources || [])]
    updated[index] = { ...updated[index], [field]: value }
    onUpdate({ ...project, resources: updated })
  }

  return (
    <div className="space-y-6 max-w-3xl">
      <div>
        <h2 className="text-lg font-semibold mb-4">Resources</h2>

        <div className="space-y-4">
          {project.resources?.map((resource, index) => (
            <Card key={resource.id || index} className="p-4">
              <div className="space-y-3">
                <div className="flex items-start justify-between gap-2">
                  <div className="flex-1 space-y-3">
                    <div className="grid grid-cols-2 gap-3">
                      <div className="space-y-2">
                        <Label>Type</Label>
                        <Select value={resource.type} onValueChange={(v) => updateResource(index, "type", v)}>
                          <SelectTrigger>
                            <SelectValue />
                          </SelectTrigger>
                          <SelectContent>
                            <SelectItem value="url:website">Website</SelectItem>
                            <SelectItem value="repository:github">GitHub Repo</SelectItem>
                            <SelectItem value="app:iosAppStore">iOS App Store</SelectItem>
                            <SelectItem value="local-link">Local Link (Project)</SelectItem>
                          </SelectContent>
                        </Select>
                      </div>

                      <div className="space-y-2">
                        <Label>Label</Label>
                        <Input
                          value={resource.label}
                          onChange={(e) => updateResource(index, "label", e.target.value)}
                        />
                      </div>
                    </div>

                    <div className="space-y-2">
                      <Label>URL / Project ID</Label>
                      {resource.type === "local-link" ? (
                        <Select value={resource.url} onValueChange={(v) => updateResource(index, "url", v)}>
                          <SelectTrigger>
                            <SelectValue placeholder="Select a project" />
                          </SelectTrigger>
                          <SelectContent>
                            {allProjects.map((p) => (
                              <SelectItem key={p.id} value={p.id}>
                                {p.title}
                              </SelectItem>
                            ))}
                          </SelectContent>
                        </Select>
                      ) : (
                        <div className="flex gap-2">
                          <Input
                            value={resource.url}
                            onChange={(e) => updateResource(index, "url", e.target.value)}
                            placeholder="https://..."
                          />
                          {resource.url && (
                            <Button variant="outline" size="icon" asChild>
                              <a href={resource.url} target="_blank" rel="noopener noreferrer">
                                <ExternalLink className="w-4 h-4" />
                              </a>
                            </Button>
                          )}
                        </div>
                      )}
                    </div>
                  </div>

                  <Button
                    variant="ghost"
                    size="icon"
                    onClick={() => removeResource(index)}
                    className="text-destructive hover:text-destructive"
                  >
                    <Trash2 className="w-4 h-4" />
                  </Button>
                </div>
              </div>
            </Card>
          ))}

          <Card className="p-4 border-dashed">
            <div className="space-y-3">
              <Label>Add New Resource</Label>
              <div className="grid grid-cols-2 gap-3">
                <Select value={newResource.type} onValueChange={(v) => setNewResource({ ...newResource, type: v })}>
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="url:website">Website</SelectItem>
                    <SelectItem value="repository:github">GitHub Repo</SelectItem>
                    <SelectItem value="app:iosAppStore">iOS App Store</SelectItem>
                    <SelectItem value="local-link">Local Link (Project)</SelectItem>
                  </SelectContent>
                </Select>

                <Input
                  placeholder="Label"
                  value={newResource.label}
                  onChange={(e) => setNewResource({ ...newResource, label: e.target.value })}
                />
              </div>

              {newResource.type === "local-link" ? (
                <Select value={newResource.url} onValueChange={(v) => setNewResource({ ...newResource, url: v })}>
                  <SelectTrigger>
                    <SelectValue placeholder="Select a project" />
                  </SelectTrigger>
                  <SelectContent>
                    {allProjects.map((p) => (
                      <SelectItem key={p.id} value={p.id}>
                        {p.title}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              ) : (
                <Input
                  placeholder="URL"
                  value={newResource.url}
                  onChange={(e) => setNewResource({ ...newResource, url: e.target.value })}
                />
              )}

              <Button onClick={addResource} className="w-full">
                <Plus className="w-4 h-4 mr-2" />
                Add Resource
              </Button>
            </div>
          </Card>
        </div>
      </div>
    </div>
  )
}
