"use client"

import type { Project, CollectionItem } from "@/lib/types"
import { Label } from "@/components/ui/label"
import { Input } from "@/components/ui/input"
import { Textarea } from "@/components/ui/textarea"
import { Button } from "@/components/ui/button"
import { Card } from "@/components/ui/card"
import { Switch } from "@/components/ui/switch"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Plus, Trash2, ImageIcon, Video, Box } from "lucide-react"
import { useState } from "react"

interface CollectionEditorProps {
  project: Project
  onUpdate: (project: Project) => void
}

export function CollectionEditor({ project, onUpdate }: CollectionEditorProps) {
  const [newItem, setNewItem] = useState<Partial<CollectionItem>>({
    type: "image",
    path: "",
    label: "",
  })

  const addItem = () => {
    if (newItem.path && newItem.type) {
      const item: CollectionItem = {
        id: crypto.randomUUID(),
        type: newItem.type as CollectionItem["type"],
        path: newItem.path,
        label: newItem.label,
        summary: newItem.summary,
        thumbnail: newItem.thumbnail,
        loop: newItem.loop,
        autoPlay: newItem.autoPlay,
      }

      onUpdate({
        ...project,
        collection: {
          ...project.collection,
          items: [...(project.collection?.items || []), item],
          updatedAt: new Date().toISOString(),
        },
      })

      setNewItem({ type: "image", path: "", label: "" })
    }
  }

  const removeItem = (index: number) => {
    onUpdate({
      ...project,
      collection: {
        ...project.collection,
        items: project.collection?.items?.filter((_, i) => i !== index),
        updatedAt: new Date().toISOString(),
      },
    })
  }

  const updateItem = (index: number, updates: Partial<CollectionItem>) => {
    const items = [...(project.collection?.items || [])]
    items[index] = { ...items[index], ...updates }
    onUpdate({
      ...project,
      collection: {
        ...project.collection,
        items,
        updatedAt: new Date().toISOString(),
      },
    })
  }

  const getItemIcon = (type: CollectionItem["type"]) => {
    switch (type) {
      case "image":
        return <ImageIcon className="w-4 h-4" />
      case "video":
        return <Video className="w-4 h-4" />
      case "3d-model":
        return <Box className="w-4 h-4" />
      default:
        return null
    }
  }

  const showMediaControls = (type: CollectionItem["type"]) => {
    return type === "video" || type === "3d-model"
  }

  return (
    <div className="space-y-6 max-w-3xl">
      <div>
        <h2 className="text-lg font-semibold mb-4">Collection Items</h2>

        <div className="space-y-4">
          {project.collection?.items?.map((item, index) => (
            <Card key={item.id} className="p-4">
              <div className="space-y-4">
                <div className="flex items-start justify-between gap-2">
                  <div className="flex items-center gap-2">
                    {getItemIcon(item.type)}
                    <span className="font-medium">{item.label || item.id}</span>
                  </div>
                  <Button
                    variant="ghost"
                    size="icon"
                    onClick={() => removeItem(index)}
                    className="text-destructive hover:text-destructive"
                  >
                    <Trash2 className="w-4 h-4" />
                  </Button>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div className="space-y-2">
                    <Label>Type</Label>
                    <Select
                      value={item.type}
                      onValueChange={(v) => updateItem(index, { type: v as CollectionItem["type"] })}
                    >
                      <SelectTrigger>
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="image">Image</SelectItem>
                        <SelectItem value="video">Video</SelectItem>
                        <SelectItem value="3d-model">3D Model</SelectItem>
                        <SelectItem value="audio">Audio</SelectItem>
                        <SelectItem value="url-link">URL Link</SelectItem>
                        <SelectItem value="game">Game</SelectItem>
                        <SelectItem value="text">Text</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>

                  <div className="space-y-2">
                    <Label>Label</Label>
                    <Input value={item.label || ""} onChange={(e) => updateItem(index, { label: e.target.value })} />
                  </div>
                </div>

                <div className="space-y-2">
                  <Label>Path / URL</Label>
                  <Input value={item.path} onChange={(e) => updateItem(index, { path: e.target.value })} />
                </div>

                <div className="space-y-2">
                  <Label>Summary</Label>
                  <Textarea
                    value={item.summary || ""}
                    onChange={(e) => updateItem(index, { summary: e.target.value })}
                    rows={2}
                  />
                </div>

                {(item.type === "url-link" || item.type === "video") && (
                  <div className="space-y-2">
                    <Label>Thumbnail</Label>
                    <Input
                      value={item.thumbnail || ""}
                      onChange={(e) => updateItem(index, { thumbnail: e.target.value })}
                      placeholder="Path to thumbnail image or video"
                    />
                  </div>
                )}

                {showMediaControls(item.type) && (
                  <div className="flex gap-4 p-3 border rounded-lg">
                    <div className="flex items-center gap-2">
                      <Switch
                        checked={item.loop || false}
                        onCheckedChange={(checked) => updateItem(index, { loop: checked })}
                      />
                      <Label>Loop</Label>
                    </div>
                    <div className="flex items-center gap-2">
                      <Switch
                        checked={item.autoPlay || false}
                        onCheckedChange={(checked) => updateItem(index, { autoPlay: checked })}
                      />
                      <Label>Auto Play</Label>
                    </div>
                  </div>
                )}
              </div>
            </Card>
          ))}

          <Card className="p-4 border-dashed">
            <div className="space-y-3">
              <Label>Add New Collection Item</Label>

              <div className="grid grid-cols-2 gap-3">
                <Select
                  value={newItem.type}
                  onValueChange={(v) => setNewItem({ ...newItem, type: v as CollectionItem["type"] })}
                >
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="image">Image</SelectItem>
                    <SelectItem value="video">Video</SelectItem>
                    <SelectItem value="3d-model">3D Model</SelectItem>
                    <SelectItem value="audio">Audio</SelectItem>
                    <SelectItem value="url-link">URL Link</SelectItem>
                    <SelectItem value="game">Game</SelectItem>
                    <SelectItem value="text">Text</SelectItem>
                  </SelectContent>
                </Select>

                <Input
                  placeholder="Label"
                  value={newItem.label}
                  onChange={(e) => setNewItem({ ...newItem, label: e.target.value })}
                />
              </div>

              <Input
                placeholder="Path or URL"
                value={newItem.path}
                onChange={(e) => setNewItem({ ...newItem, path: e.target.value })}
              />

              <Textarea
                placeholder="Summary (optional)"
                value={newItem.summary || ""}
                onChange={(e) => setNewItem({ ...newItem, summary: e.target.value })}
                rows={2}
              />

              {(newItem.type === "url-link" || newItem.type === "video") && (
                <Input
                  placeholder="Thumbnail path (optional)"
                  value={newItem.thumbnail || ""}
                  onChange={(e) => setNewItem({ ...newItem, thumbnail: e.target.value })}
                />
              )}

              {showMediaControls(newItem.type as CollectionItem["type"]) && (
                <div className="flex gap-4 p-3 border rounded-lg">
                  <div className="flex items-center gap-2">
                    <Switch
                      checked={newItem.loop || false}
                      onCheckedChange={(checked) => setNewItem({ ...newItem, loop: checked })}
                    />
                    <Label>Loop</Label>
                  </div>
                  <div className="flex items-center gap-2">
                    <Switch
                      checked={newItem.autoPlay || false}
                      onCheckedChange={(checked) => setNewItem({ ...newItem, autoPlay: checked })}
                    />
                    <Label>Auto Play</Label>
                  </div>
                </div>
              )}

              <Button onClick={addItem} className="w-full">
                <Plus className="w-4 h-4 mr-2" />
                Add Item
              </Button>
            </div>
          </Card>

          {project.collection && (
            <div className="pt-4 border-t space-y-2">
              <Label>Collection Thumbnails Directory</Label>
              <Input
                value={project.collection.thumbnails || ""}
                onChange={(e) =>
                  onUpdate({
                    ...project,
                    collection: {
                      ...project.collection,
                      thumbnails: e.target.value,
                    },
                  })
                }
                placeholder="e.g., _collection_thumbnails"
              />
            </div>
          )}
        </div>
      </div>
    </div>
  )
}
