"use client"

import type { Project, ProjectConfiguration } from "@/lib/types"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Switch } from "@/components/ui/switch"
import { CollectionEditor } from "@/components/collection-editor"
import { MetadataEditor } from "@/components/editors/metadata-editor"
import { ImagesEditor } from "@/components/editors/images-editor"
import { ResourcesEditor } from "./editors/resource-editor"

interface ProjectEditorProps {
  project: Project
  allProjects: Project[]
  config: ProjectConfiguration
  onUpdate: (project: Project) => void
}

export function ProjectEditor({ project, allProjects, config, onUpdate }: ProjectEditorProps) {
  const updateField = <K extends keyof Project>(field: K, value: Project[K]) => {
    onUpdate({ ...project, [field]: value })
  }

  return (
    <div className="p-6 max-w-5xl mx-auto">
      <Tabs defaultValue="basic" className="w-full">
        <TabsList className="grid w-full grid-cols-5">
          <TabsTrigger value="basic">Basic Info</TabsTrigger>
          <TabsTrigger value="tags">Tags & Classification</TabsTrigger>
          <TabsTrigger value="content">Content</TabsTrigger>
          <TabsTrigger value="media">Media</TabsTrigger>
          <TabsTrigger value="collection">Collection</TabsTrigger>
        </TabsList>

        <TabsContent value="basic" className="space-y-6 mt-6">
          <Card>
            <CardHeader>
              <CardTitle>Basic Information</CardTitle>
              <CardDescription>Core project details and metadata</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="title">Title</Label>
                  <Input
                    id="title"
                    value={project.title}
                    onChange={(e) => updateField("title", e.target.value)}
                    placeholder="Project title"
                  />
                </div>

                <div className="space-y-2">
                  <Label htmlFor="subtitle">Subtitle</Label>
                  <Input
                    id="subtitle"
                    value={project.subtitle || ""}
                    onChange={(e) => updateField("subtitle", e.target.value)}
                    placeholder="Optional subtitle"
                  />
                </div>
              </div>

              <div className="space-y-2">
                <Label htmlFor="summary">Summary</Label>
                <Textarea
                  id="summary"
                  value={project.summary}
                  onChange={(e) => updateField("summary", e.target.value)}
                  placeholder="Brief project summary"
                  rows={3}
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="domain">Domain</Label>
                  <Select value={project.domain} onValueChange={(value) => updateField("domain", value)}>
                    <SelectTrigger id="domain">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {config.domains.map((domain) => (
                        <SelectItem key={domain} value={domain}>
                          {domain}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>

                <div className="space-y-2">
                  <Label htmlFor="category">Category</Label>
                  <Select value={project.category || ""} onValueChange={(value) => updateField("category", value)}>
                    <SelectTrigger id="category">
                      <SelectValue placeholder="Select category" />
                    </SelectTrigger>
                    <SelectContent>
                      {(config.domainCategories[project.domain] || []).map((category) => (
                        <SelectItem key={category} value={category}>
                          {category}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="grid grid-cols-3 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="status">Status</Label>
                  <Select value={project.status} onValueChange={(value) => updateField("status", value)}>
                    <SelectTrigger id="status">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {config.statuses.map((status) => (
                        <SelectItem key={status} value={status}>
                          {status}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>

                <div className="space-y-2">
                  <Label htmlFor="visibility">Visibility</Label>
                  <Select value={project.visibility} onValueChange={(value) => updateField("visibility", value)}>
                    <SelectTrigger id="visibility">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {config.visibilityOptions.map((visibility) => (
                        <SelectItem key={visibility} value={visibility}>
                          {visibility}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>

                <div className="space-y-2">
                  <Label htmlFor="subStatus">Sub Status</Label>
                  <Select value={project.subStatus || ""} onValueChange={(value) => updateField("subStatus", value)}>
                    <SelectTrigger id="subStatus">
                      <SelectValue placeholder="Select sub-status" />
                    </SelectTrigger>
                    <SelectContent>
                      {(config.statusSubstatuses[project.status] || []).map((substatus) => (
                        <SelectItem key={substatus} value={substatus}>
                          {substatus}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <Switch
                    id="starred"
                    checked={project.starred || false}
                    onCheckedChange={(checked) => updateField("starred", checked)}
                  />
                  <Label htmlFor="starred">Starred</Label>
                </div>

                <div className="flex items-center gap-2">
                  <Switch
                    id="requiresFollowUp"
                    checked={project.requiresFollowUp || false}
                    onCheckedChange={(checked) => updateField("requiresFollowUp", checked)}
                  />
                  <Label htmlFor="requiresFollowUp">Requires Follow-up</Label>
                </div>
              </div>
            </CardContent>
          </Card>
        </TabsContent>

        <TabsContent value="tags" className="space-y-6 mt-6">
          <MetadataEditor project={project} allProjects={allProjects} onUpdate={onUpdate} />
        </TabsContent>

        <TabsContent value="content" className="space-y-6 mt-6">
          <Card>
            <CardHeader>
              <CardTitle>Content Details</CardTitle>
              <CardDescription>Detailed descriptions and story</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="space-y-2">
                <Label htmlFor="description">Description</Label>
                <Textarea
                  id="description"
                  value={project.description || ""}
                  onChange={(e) => updateField("description", e.target.value)}
                  placeholder="Detailed project description"
                  rows={6}
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="story">Story</Label>
                <Textarea
                  id="story"
                  value={project.story || ""}
                  onChange={(e) => updateField("story", e.target.value)}
                  placeholder="Project story or narrative"
                  rows={6}
                />
              </div>
            </CardContent>
          </Card>

          <ResourcesEditor project={project} allProjects={allProjects} onUpdate={onUpdate} />
        </TabsContent>

        <TabsContent value="media" className="space-y-6 mt-6">
          <ImagesEditor project={project} onUpdate={onUpdate} />
        </TabsContent>

        <TabsContent value="collection" className="mt-6">
          <CollectionEditor project={project} allProjects={allProjects} onUpdate={onUpdate} />
        </TabsContent>
      </Tabs>
    </div>
  )
}
