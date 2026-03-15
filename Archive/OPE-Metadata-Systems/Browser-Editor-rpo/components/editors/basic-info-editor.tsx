"use client"

import type { Project } from "@/lib/types"
import { Label } from "@/components/ui/label"
import { Input } from "@/components/ui/input"
import { Textarea } from "@/components/ui/textarea"
import { Switch } from "@/components/ui/switch"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"

interface BasicInfoEditorProps {
  project: Project
  onUpdate: (project: Project) => void
}

export function BasicInfoEditor({ project, onUpdate }: BasicInfoEditorProps) {
  const updateField = (field: keyof Project, value: any) => {
    onUpdate({ ...project, [field]: value })
  }

  return (
    <div className="space-y-6 max-w-3xl">
      <div>
        <h2 className="text-lg font-semibold mb-4">Basic Information</h2>

        <div className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="id">Project ID</Label>
              <Input
                id="id"
                value={project.id}
                onChange={(e) => updateField("id", e.target.value)}
                className="font-mono text-sm"
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="domain">Domain</Label>
              <Select value={project.domain} onValueChange={(v) => updateField("domain", v)}>
                <SelectTrigger id="domain">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="Creative">Creative</SelectItem>
                  <SelectItem value="Technology">Technology</SelectItem>
                  <SelectItem value="Business">Business</SelectItem>
                  <SelectItem value="Education">Education</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>

          <div className="space-y-2">
            <Label htmlFor="title">Title</Label>
            <Input id="title" value={project.title} onChange={(e) => updateField("title", e.target.value)} />
          </div>

          <div className="space-y-2">
            <Label htmlFor="subtitle">Subtitle</Label>
            <Input
              id="subtitle"
              value={project.subtitle || ""}
              onChange={(e) => updateField("subtitle", e.target.value)}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="summary">Summary</Label>
            <Textarea
              id="summary"
              value={project.summary}
              onChange={(e) => updateField("summary", e.target.value)}
              rows={3}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="description">Description</Label>
            <Textarea
              id="description"
              value={project.description || ""}
              onChange={(e) => updateField("description", e.target.value)}
              rows={5}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="story">Story</Label>
            <Textarea
              id="story"
              value={project.story || ""}
              onChange={(e) => updateField("story", e.target.value)}
              rows={5}
            />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="status">Status</Label>
              <Select value={project.status} onValueChange={(v) => updateField("status", v)}>
                <SelectTrigger id="status">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="idea">Idea</SelectItem>
                  <SelectItem value="in_progress">In Progress</SelectItem>
                  <SelectItem value="on_hold">On Hold</SelectItem>
                  <SelectItem value="done">Done</SelectItem>
                  <SelectItem value="archived">Archived</SelectItem>
                </SelectContent>
              </Select>
            </div>

            <div className="space-y-2">
              <Label htmlFor="subStatus">Sub Status</Label>
              <Input
                id="subStatus"
                value={project.subStatus || ""}
                onChange={(e) => updateField("subStatus", e.target.value)}
                placeholder="e.g., blocked, released"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="category">Category</Label>
              <Input
                id="category"
                value={project.category || ""}
                onChange={(e) => updateField("category", e.target.value)}
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="visibility">Visibility</Label>
              <Select value={project.visibility} onValueChange={(v) => updateField("visibility", v)}>
                <SelectTrigger id="visibility">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="public">Public</SelectItem>
                  <SelectItem value="private">Private</SelectItem>
                  <SelectItem value="unlisted">Unlisted</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>

          <div className="flex items-center justify-between p-4 border rounded-lg">
            <div className="space-y-0.5">
              <Label htmlFor="starred">Starred</Label>
              <p className="text-sm text-muted-foreground">Mark this project as starred</p>
            </div>
            <Switch
              id="starred"
              checked={project.starred || false}
              onCheckedChange={(checked) => updateField("starred", checked)}
            />
          </div>

          <div className="flex items-center justify-between p-4 border rounded-lg">
            <div className="space-y-0.5">
              <Label htmlFor="requiresFollowUp">Requires Follow Up</Label>
              <p className="text-sm text-muted-foreground">Flag for follow-up action</p>
            </div>
            <Switch
              id="requiresFollowUp"
              checked={project.requiresFollowUp || false}
              onCheckedChange={(checked) => updateField("requiresFollowUp", checked)}
            />
          </div>
        </div>
      </div>
    </div>
  )
}
