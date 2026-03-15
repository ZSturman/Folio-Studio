"use client"

import type { Project, CollectionItem, Resource } from "@/lib/types"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Switch } from "@/components/ui/switch"
import { Badge } from "@/components/ui/badge"
import { Plus, Trash2, GripVertical, X } from "lucide-react"
import { useState } from "react"
import { ScrollArea } from "@/components/ui/scroll-area"
import { ImageUploadWithCrop } from "@/components/image-upload-with-crop"

interface CollectionEditorProps {
  project: Project
  allProjects: Project[]
  onUpdate: (project: Project) => void
}

export function CollectionEditor({ project, allProjects, onUpdate }: CollectionEditorProps) {
  const [selectedItemIndex, setSelectedItemIndex] = useState<number | null>(null)
  const items = project.collection?.items || []
  const selectedItem = selectedItemIndex !== null ? items[selectedItemIndex] : null

  const updateCollection = (updates: Partial<Project["collection"]>) => {
    onUpdate({
      ...project,
      collection: {
        ...project.collection,
        ...updates,
      },
    })
  }

  const addItem = () => {
    const newItem: CollectionItem = {
      id: `item-${Date.now()}`,
      path: "",
      type: "image",
      label: "New Item",
    }
    updateCollection({
      items: [...items, newItem],
    })
    setSelectedItemIndex(items.length)
  }

  const updateItem = (index: number, updates: Partial<CollectionItem>) => {
    const updatedItems = [...items]
    updatedItems[index] = { ...updatedItems[index], ...updates }
    updateCollection({ items: updatedItems })
  }

  const deleteItem = (index: number) => {
    const updatedItems = items.filter((_, i) => i !== index)
    updateCollection({ items: updatedItems })
    if (selectedItemIndex === index) {
      setSelectedItemIndex(null)
    } else if (selectedItemIndex !== null && selectedItemIndex > index) {
      setSelectedItemIndex(selectedItemIndex - 1)
    }
  }

  const addResource = (itemIndex: number) => {
    const item = items[itemIndex]
    const newResource: Resource = {
      id: `resource-${Date.now()}`,
      type: "link",
      label: "New Resource",
      url: "",
    }
    updateItem(itemIndex, {
      resources: [...(item.resources || []), newResource],
    })
  }

  const updateResource = (itemIndex: number, resourceIndex: number, updates: Partial<Resource>) => {
    const item = items[itemIndex]
    const updatedResources = [...(item.resources || [])]
    updatedResources[resourceIndex] = { ...updatedResources[resourceIndex], ...updates }
    updateItem(itemIndex, { resources: updatedResources })
  }

  const deleteResource = (itemIndex: number, resourceIndex: number) => {
    const item = items[itemIndex]
    const updatedResources = (item.resources || []).filter((_, i) => i !== resourceIndex)
    updateItem(itemIndex, { resources: updatedResources })
  }

  return (
    <div className="grid grid-cols-3 gap-6">
      <Card className="col-span-1">
        <CardHeader>
          <div className="flex items-center justify-between">
            <div>
              <CardTitle>Collection Items</CardTitle>
              <CardDescription>{items.length} items</CardDescription>
            </div>
            <Button onClick={addItem} size="sm">
              <Plus className="w-4 h-4" />
            </Button>
          </div>
        </CardHeader>
        <CardContent className="p-0">
          <ScrollArea className="h-[600px]">
            <div className="p-4 space-y-2">
              {items.map((item, index) => (
                <button
                  key={item.id}
                  onClick={() => setSelectedItemIndex(index)}
                  className={`w-full text-left p-3 rounded-lg border transition-colors flex items-center gap-2 ${
                    selectedItemIndex === index ? "bg-accent border-border" : "hover:bg-accent/50"
                  }`}
                >
                  <GripVertical className="w-4 h-4 text-muted-foreground flex-shrink-0" />
                  <div className="flex-1 min-w-0">
                    <div className="font-medium text-sm truncate">{item.label || "Untitled"}</div>
                    <div className="text-xs text-muted-foreground truncate">{item.path || "No path"}</div>
                    <Badge variant="outline" className="text-xs mt-1">
                      {item.type}
                    </Badge>
                  </div>
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={(e) => {
                      e.stopPropagation()
                      deleteItem(index)
                    }}
                    className="flex-shrink-0"
                  >
                    <Trash2 className="w-4 h-4 text-destructive" />
                  </Button>
                </button>
              ))}
            </div>
          </ScrollArea>
        </CardContent>
      </Card>

      <Card className="col-span-2">
        <CardHeader>
          <CardTitle>Item Details</CardTitle>
          <CardDescription>
            {selectedItem ? `Editing: ${selectedItem.label || "Untitled"}` : "Select an item to edit"}
          </CardDescription>
        </CardHeader>
        <CardContent>
          {selectedItem && selectedItemIndex !== null ? (
            <ScrollArea className="h-[600px] pr-4">
              <div className="space-y-6">
                <div className="space-y-4">
                  <div className="space-y-2">
                    <Label htmlFor="item-id">ID</Label>
                    <Input
                      id="item-id"
                      value={selectedItem.id}
                      onChange={(e) => updateItem(selectedItemIndex, { id: e.target.value })}
                      placeholder="item-id"
                    />
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="item-label">Label</Label>
                    <Input
                      id="item-label"
                      value={selectedItem.label || ""}
                      onChange={(e) => updateItem(selectedItemIndex, { label: e.target.value })}
                      placeholder="Item label"
                    />
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="item-path">Path</Label>
                    <Input
                      id="item-path"
                      value={selectedItem.path}
                      onChange={(e) => updateItem(selectedItemIndex, { path: e.target.value })}
                      placeholder="/path/to/file"
                    />
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="item-type">Type</Label>
                    <Select
                      value={selectedItem.type}
                      onValueChange={(value) =>
                        updateItem(selectedItemIndex, {
                          type: value as CollectionItem["type"],
                        })
                      }
                    >
                      <SelectTrigger id="item-type">
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="image">Image</SelectItem>
                        <SelectItem value="video">Video</SelectItem>
                        <SelectItem value="3d-model">3D Model</SelectItem>
                        <SelectItem value="game">Game</SelectItem>
                        <SelectItem value="text">Text</SelectItem>
                        <SelectItem value="audio">Audio</SelectItem>
                        <SelectItem value="url-link">URL Link</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="item-summary">Summary</Label>
                    <Textarea
                      id="item-summary"
                      value={selectedItem.summary || ""}
                      onChange={(e) => updateItem(selectedItemIndex, { summary: e.target.value })}
                      placeholder="Item summary"
                      rows={3}
                    />
                  </div>

                  <ImageUploadWithCrop
                    label="Thumbnail"
                    value={selectedItem.thumbnail || ""}
                    onChange={(value) => updateItem(selectedItemIndex, { thumbnail: value })}
                    aspectRatio="square"
                  />

                  {(selectedItem.type === "video" ||
                    selectedItem.type === "audio" ||
                    selectedItem.type === "3d-model") && (
                    <div className="flex gap-4">
                      <div className="flex items-center gap-2">
                        <Switch
                          id="item-loop"
                          checked={selectedItem.loop || false}
                          onCheckedChange={(checked) => updateItem(selectedItemIndex, { loop: checked })}
                        />
                        <Label htmlFor="item-loop">Loop</Label>
                      </div>

                      <div className="flex items-center gap-2">
                        <Switch
                          id="item-autoplay"
                          checked={selectedItem.autoPlay || false}
                          onCheckedChange={(checked) => updateItem(selectedItemIndex, { autoPlay: checked })}
                        />
                        <Label htmlFor="item-autoplay">Auto Play</Label>
                      </div>
                    </div>
                  )}
                </div>

                <div className="space-y-4">
                  <div className="flex items-center justify-between">
                    <Label>Resources</Label>
                    <Button onClick={() => addResource(selectedItemIndex)} size="sm" variant="outline">
                      <Plus className="w-4 h-4 mr-2" />
                      Add Resource
                    </Button>
                  </div>

                  <div className="space-y-3">
                    {(selectedItem.resources || []).map((resource, resourceIndex) => (
                      <Card key={resource.id || resourceIndex}>
                        <CardContent className="p-4 space-y-3">
                          <div className="flex items-center justify-between">
                            <Badge variant="secondary">{resource.type}</Badge>
                            <Button
                              variant="ghost"
                              size="sm"
                              onClick={() => deleteResource(selectedItemIndex, resourceIndex)}
                            >
                              <X className="w-4 h-4 text-destructive" />
                            </Button>
                          </div>

                          <div className="space-y-2">
                            <Label>Resource ID</Label>
                            <Input
                              value={resource.id || ""}
                              onChange={(e) => updateResource(selectedItemIndex, resourceIndex, { id: e.target.value })}
                              placeholder="resource-id"
                            />
                          </div>

                          <div className="space-y-2">
                            <Label>Type</Label>
                            <Select
                              value={resource.type}
                              onValueChange={(value) =>
                                updateResource(selectedItemIndex, resourceIndex, { type: value })
                              }
                            >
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
                              onChange={(e) =>
                                updateResource(selectedItemIndex, resourceIndex, { label: e.target.value })
                              }
                              placeholder="Resource label"
                            />
                          </div>

                          <div className="space-y-2">
                            <Label>URL / Project ID</Label>
                            {resource.type === "local-link" ? (
                              <Select
                                value={resource.url}
                                onValueChange={(value) =>
                                  updateResource(selectedItemIndex, resourceIndex, { url: value })
                                }
                              >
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
                                value={resource.url}
                                onChange={(e) =>
                                  updateResource(selectedItemIndex, resourceIndex, { url: e.target.value })
                                }
                                placeholder="https://example.com/resource"
                              />
                            )}
                          </div>
                        </CardContent>
                      </Card>
                    ))}
                  </div>
                </div>
              </div>
            </ScrollArea>
          ) : (
            <div className="flex items-center justify-center h-[600px] text-muted-foreground">
              Select an item from the list to edit its details
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
