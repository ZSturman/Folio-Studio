"use client"

import type { Project } from "@/lib/types"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { ImageUploadWithCrop } from "@/components/image-upload-with-crop"

interface ImagesEditorProps {
  project: Project
  onUpdate: (project: Project) => void
}

export function ImagesEditor({ project, onUpdate }: ImagesEditorProps) {
  const updateImage = (key: string, value: string) => {
    onUpdate({
      ...project,
      images: {
        ...project.images,
        [key]: value,
      },
    })
  }

  return (
    <div className="space-y-6 max-w-4xl">
      <Card>
        <CardHeader>
          <CardTitle>Project Images</CardTitle>
          <CardDescription>Upload or provide URLs for project images</CardDescription>
        </CardHeader>
        <CardContent className="space-y-6">
          <ImageUploadWithCrop
            label="Thumbnail (Square)"
            value={project.thumbnail || ""}
            onChange={(value) => onUpdate({ ...project, thumbnail: value })}
            aspectRatio="square"
          />

          <div className="grid grid-cols-2 gap-6">
            <ImageUploadWithCrop
              label="Banner"
              value={project.images?.banner || ""}
              onChange={(value) => updateImage("banner", value)}
            />

            <ImageUploadWithCrop
              label="Icon (Circle)"
              value={project.images?.iconCircle || ""}
              onChange={(value) => updateImage("iconCircle", value)}
              aspectRatio="square"
            />

            <ImageUploadWithCrop
              label="Icon (Square)"
              value={project.images?.iconSquare || ""}
              onChange={(value) => updateImage("iconSquare", value)}
              aspectRatio="square"
            />

            <ImageUploadWithCrop
              label="Poster (Landscape)"
              value={project.images?.posterLandscape || ""}
              onChange={(value) => updateImage("posterLandscape", value)}
            />

            <ImageUploadWithCrop
              label="Poster (Portrait)"
              value={project.images?.posterPortrait || ""}
              onChange={(value) => updateImage("posterPortrait", value)}
            />

            <ImageUploadWithCrop
              label="Images Thumbnail"
              value={project.images?.thumbnail || ""}
              onChange={(value) => updateImage("thumbnail", value)}
              aspectRatio="square"
            />
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
