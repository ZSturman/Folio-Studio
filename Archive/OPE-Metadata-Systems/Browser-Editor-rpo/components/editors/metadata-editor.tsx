"use client"

import type { Project } from "@/lib/types"
import { Label } from "@/components/ui/label"
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { X, Plus } from "lucide-react"
import { useState, useMemo } from "react"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"

interface MetadataEditorProps {
  project: Project
  allProjects: Project[]
  onUpdate: (project: Project) => void
}

export function MetadataEditor({ project, allProjects, onUpdate }: MetadataEditorProps) {
  const [newTag, setNewTag] = useState("")
  const [newMedium, setNewMedium] = useState("")
  const [newGenre, setNewGenre] = useState("")
  const [newTopic, setNewTopic] = useState("")
  const [filterDomain, setFilterDomain] = useState<string>("all")
  const [filterCategory, setFilterCategory] = useState<string>("all")

  const allTags = useMemo(() => {
    const tags = new Set<string>()
    allProjects.forEach((p) => {
      if (filterDomain !== "all" && p.domain !== filterDomain) return
      if (filterCategory !== "all" && p.category !== filterCategory) return
      p.tags?.forEach((tag) => tags.add(tag))
    })
    return Array.from(tags).sort()
  }, [allProjects, filterDomain, filterCategory])

  const allMediums = useMemo(() => {
    const mediums = new Set<string>()
    allProjects.forEach((p) => {
      if (filterDomain !== "all" && p.domain !== filterDomain) return
      if (filterCategory !== "all" && p.category !== filterCategory) return
      p.mediums?.forEach((medium) => mediums.add(medium))
    })
    return Array.from(mediums).sort()
  }, [allProjects, filterDomain, filterCategory])

  const allGenres = useMemo(() => {
    const genres = new Set<string>()
    allProjects.forEach((p) => {
      if (filterDomain !== "all" && p.domain !== filterDomain) return
      if (filterCategory !== "all" && p.category !== filterCategory) return
      p.genres?.forEach((genre) => genres.add(genre))
    })
    return Array.from(genres).sort()
  }, [allProjects, filterDomain, filterCategory])

  const allTopics = useMemo(() => {
    const topics = new Set<string>()
    allProjects.forEach((p) => {
      if (filterDomain !== "all" && p.domain !== filterDomain) return
      if (filterCategory !== "all" && p.category !== filterCategory) return
      p.topics?.forEach((topic) => topics.add(topic))
    })
    return Array.from(topics).sort()
  }, [allProjects, filterDomain, filterCategory])

  const allDomains = useMemo(() => {
    const domains = new Set<string>()
    allProjects.forEach((p) => domains.add(p.domain))
    return Array.from(domains).sort()
  }, [allProjects])

  const allCategories = useMemo(() => {
    const categories = new Set<string>()
    allProjects.forEach((p) => {
      if (p.category) categories.add(p.category)
    })
    return Array.from(categories).sort()
  }, [allProjects])

  const addTag = (tag?: string) => {
    const tagToAdd = tag || newTag.trim()
    if (tagToAdd && !project.tags?.includes(tagToAdd)) {
      onUpdate({
        ...project,
        tags: [...(project.tags || []), tagToAdd],
      })
      setNewTag("")
    }
  }

  const removeTag = (index: number) => {
    onUpdate({
      ...project,
      tags: project.tags?.filter((_, i) => i !== index),
    })
  }

  const addMedium = (medium?: string) => {
    const mediumToAdd = medium || newMedium.trim()
    if (mediumToAdd && !project.mediums?.includes(mediumToAdd)) {
      onUpdate({
        ...project,
        mediums: [...(project.mediums || []), mediumToAdd],
      })
      setNewMedium("")
    }
  }

  const removeMedium = (index: number) => {
    onUpdate({
      ...project,
      mediums: project.mediums?.filter((_, i) => i !== index),
    })
  }

  const addGenre = (genre?: string) => {
    const genreToAdd = genre || newGenre.trim()
    if (genreToAdd && !project.genres?.includes(genreToAdd)) {
      onUpdate({
        ...project,
        genres: [...(project.genres || []), genreToAdd],
      })
      setNewGenre("")
    }
  }

  const removeGenre = (index: number) => {
    onUpdate({
      ...project,
      genres: project.genres?.filter((_, i) => i !== index),
    })
  }

  const addTopic = (topic?: string) => {
    const topicToAdd = topic || newTopic.trim()
    if (topicToAdd && !project.topics?.includes(topicToAdd)) {
      onUpdate({
        ...project,
        topics: [...(project.topics || []), topicToAdd],
      })
      setNewTopic("")
    }
  }

  const removeTopic = (index: number) => {
    onUpdate({
      ...project,
      topics: project.topics?.filter((_, i) => i !== index),
    })
  }

  return (
    <div className="space-y-6 max-w-3xl">
      <Card>
        <CardHeader>
          <CardTitle>Filters</CardTitle>
          <CardDescription>Filter existing options by domain and category</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label>Filter by Domain</Label>
              <Select value={filterDomain} onValueChange={setFilterDomain}>
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All Domains</SelectItem>
                  {allDomains.map((domain) => (
                    <SelectItem key={domain} value={domain}>
                      {domain}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>

            <div className="space-y-2">
              <Label>Filter by Category</Label>
              <Select value={filterCategory} onValueChange={setFilterCategory}>
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All Categories</SelectItem>
                  {allCategories.map((category) => (
                    <SelectItem key={category} value={category}>
                      {category}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          </div>
        </CardContent>
      </Card>

      <div>
        <h2 className="text-lg font-semibold mb-4">Metadata</h2>

        <div className="space-y-6">
          <div className="space-y-3">
            <Label>Tags</Label>
            <div className="flex gap-2">
              <Select value="" onValueChange={(value) => addTag(value)}>
                <SelectTrigger className="flex-1">
                  <SelectValue placeholder="Select existing tag..." />
                </SelectTrigger>
                <SelectContent>
                  {allTags.map((tag) => (
                    <SelectItem key={tag} value={tag}>
                      {tag}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="flex gap-2">
              <Input
                value={newTag}
                onChange={(e) => setNewTag(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addTag()}
                placeholder="Or add a new tag..."
              />
              <Button onClick={() => addTag()} size="icon">
                <Plus className="w-4 h-4" />
              </Button>
            </div>
            <div className="flex flex-wrap gap-2">
              {project.tags?.map((tag, index) => (
                <Badge key={index} variant="secondary" className="gap-1">
                  {tag}
                  <button onClick={() => removeTag(index)} className="hover:text-destructive">
                    <X className="w-3 h-3" />
                  </button>
                </Badge>
              ))}
            </div>
          </div>

          <div className="space-y-3">
            <Label>Mediums</Label>
            <div className="flex gap-2">
              <Select value="" onValueChange={(value) => addMedium(value)}>
                <SelectTrigger className="flex-1">
                  <SelectValue placeholder="Select existing medium..." />
                </SelectTrigger>
                <SelectContent>
                  {allMediums.map((medium) => (
                    <SelectItem key={medium} value={medium}>
                      {medium}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="flex gap-2">
              <Input
                value={newMedium}
                onChange={(e) => setNewMedium(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addMedium()}
                placeholder="Or add a new medium..."
              />
              <Button onClick={() => addMedium()} size="icon">
                <Plus className="w-4 h-4" />
              </Button>
            </div>
            <div className="flex flex-wrap gap-2">
              {project.mediums?.map((medium, index) => (
                <Badge key={index} variant="secondary" className="gap-1">
                  {medium}
                  <button onClick={() => removeMedium(index)} className="hover:text-destructive">
                    <X className="w-3 h-3" />
                  </button>
                </Badge>
              ))}
            </div>
          </div>

          <div className="space-y-3">
            <Label>Genres</Label>
            <div className="flex gap-2">
              <Select value="" onValueChange={(value) => addGenre(value)}>
                <SelectTrigger className="flex-1">
                  <SelectValue placeholder="Select existing genre..." />
                </SelectTrigger>
                <SelectContent>
                  {allGenres.map((genre) => (
                    <SelectItem key={genre} value={genre}>
                      {genre}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="flex gap-2">
              <Input
                value={newGenre}
                onChange={(e) => setNewGenre(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addGenre()}
                placeholder="Or add a new genre..."
              />
              <Button onClick={() => addGenre()} size="icon">
                <Plus className="w-4 h-4" />
              </Button>
            </div>
            <div className="flex flex-wrap gap-2">
              {project.genres?.map((genre, index) => (
                <Badge key={index} variant="secondary" className="gap-1">
                  {genre}
                  <button onClick={() => removeGenre(index)} className="hover:text-destructive">
                    <X className="w-3 h-3" />
                  </button>
                </Badge>
              ))}
            </div>
          </div>

          <div className="space-y-3">
            <Label>Topics</Label>
            <div className="flex gap-2">
              <Select value="" onValueChange={(value) => addTopic(value)}>
                <SelectTrigger className="flex-1">
                  <SelectValue placeholder="Select existing topic..." />
                </SelectTrigger>
                <SelectContent>
                  {allTopics.map((topic) => (
                    <SelectItem key={topic} value={topic}>
                      {topic}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="flex gap-2">
              <Input
                value={newTopic}
                onChange={(e) => setNewTopic(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addTopic()}
                placeholder="Or add a new topic..."
              />
              <Button onClick={() => addTopic()} size="icon">
                <Plus className="w-4 h-4" />
              </Button>
            </div>
            <div className="flex flex-wrap gap-2">
              {project.topics?.map((topic, index) => (
                <Badge key={index} variant="secondary" className="gap-1">
                  {topic}
                  <button onClick={() => removeTopic(index)} className="hover:text-destructive">
                    <X className="w-3 h-3" />
                  </button>
                </Badge>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-3 gap-4 pt-4 border-t">
            <div className="space-y-2">
              <Label>Created At</Label>
              <Input
                type="datetime-local"
                value={project.createdAt.slice(0, 16)}
                onChange={(e) =>
                  onUpdate({
                    ...project,
                    createdAt: new Date(e.target.value).toISOString(),
                  })
                }
              />
            </div>

            <div className="space-y-2">
              <Label>Updated At</Label>
              <Input
                type="datetime-local"
                value={project.updatedAt.slice(0, 16)}
                onChange={(e) =>
                  onUpdate({
                    ...project,
                    updatedAt: new Date(e.target.value).toISOString(),
                  })
                }
              />
            </div>

            <div className="space-y-2">
              <Label>Reviewed</Label>
              <Input
                type="datetime-local"
                value={project.reviewed?.slice(0, 16) || ""}
                onChange={(e) =>
                  onUpdate({
                    ...project,
                    reviewed: e.target.value ? new Date(e.target.value).toISOString() : undefined,
                  })
                }
              />
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
