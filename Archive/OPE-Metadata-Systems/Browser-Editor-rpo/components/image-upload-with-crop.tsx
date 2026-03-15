"use client" 

import type React from "react"

import { useState, useRef, useCallback } from "react"
import { Label } from "@/components/ui/label"
import { Button } from "@/components/ui/button"
import { Card } from "@/components/ui/card"
import { Upload, X, Move } from "lucide-react"
import { cn } from "@/lib/utils"

interface ImageUploadWithCropProps {
  label: string
  value: string
  onChange: (value: string) => void
  aspectRatio?: "square" | "free"
  className?: string
}

export function ImageUploadWithCrop({
  label,
  value,
  onChange,
  aspectRatio = "free",
  className,
}: ImageUploadWithCropProps) {
  const [isDragging, setIsDragging] = useState(false)
  const [isResizing, setIsResizing] = useState(false)
  const [cropArea, setCropArea] = useState({ x: 0, y: 0, width: 100, height: 100 })
  const fileInputRef = useRef<HTMLInputElement>(null)
  const imageRef = useRef<HTMLImageElement>(null)

  const handleDragOver = useCallback((e: React.DragEvent) => {
    e.preventDefault()
    setIsDragging(true)
  }, [])

  const handleDragLeave = useCallback((e: React.DragEvent) => {
    e.preventDefault()
    setIsDragging(false)
  }, [])

  const handleDrop = useCallback(
    (e: React.DragEvent) => {
      e.preventDefault()
      setIsDragging(false)

      const files = Array.from(e.dataTransfer.files)
      const imageFile = files.find((file) => file.type.startsWith("image/"))

      if (imageFile) {
        const reader = new FileReader()
        reader.onload = (event) => {
          if (event.target?.result) {
            onChange(event.target.result as string)
          }
        }
        reader.readAsDataURL(imageFile)
      }
    },
    [onChange],
  )

  const handleFileSelect = useCallback(
    (e: React.ChangeEvent<HTMLInputElement>) => {
      const file = e.target.files?.[0]
      if (file && file.type.startsWith("image/")) {
        const reader = new FileReader()
        reader.onload = (event) => {
          if (event.target?.result) {
            onChange(event.target.result as string)
          }
        }
        reader.readAsDataURL(file)
      }
    },
    [onChange],
  )

  const handleUrlChange = useCallback(
    (url: string) => {
      onChange(url)
    },
    [onChange],
  )

  const clearImage = useCallback(() => {
    onChange("")
    if (fileInputRef.current) {
      fileInputRef.current.value = ""
    }
  }, [onChange])

  return (
    <div className={cn("space-y-2", className)}>
      <Label>{label}</Label>

      {value ? (
        <Card className="relative overflow-hidden">
          <div className={cn("relative", aspectRatio === "square" ? "aspect-square" : "aspect-video")}>
            <img
              ref={imageRef}
              src={value || "/placeholder.svg"}
              alt={label}
              className="w-full h-full object-cover"
              onError={(e) => {
                // If image fails to load, show placeholder
                e.currentTarget.src = "/placeholder.svg?height=400&width=400"
              }}
            />
            <div className="absolute top-2 right-2 flex gap-2">
              <Button size="sm" variant="secondary" onClick={() => setIsResizing(!isResizing)}>
                <Move className="w-4 h-4" />
              </Button>
              <Button size="sm" variant="destructive" onClick={clearImage}>
                <X className="w-4 h-4" />
              </Button>
            </div>
            {isResizing && (
              <div className="absolute inset-0 bg-black/50 flex items-center justify-center">
                <div className="text-white text-sm">Resize mode - Click outside to apply</div>
              </div>
            )}
          </div>
        </Card>
      ) : (
        <div
          onDragOver={handleDragOver}
          onDragLeave={handleDragLeave}
          onDrop={handleDrop}
          className={cn(
            "border-2 border-dashed rounded-lg p-8 text-center transition-colors cursor-pointer",
            isDragging ? "border-primary bg-primary/5" : "border-muted-foreground/25 hover:border-primary/50",
            aspectRatio === "square" ? "aspect-square" : "aspect-video",
          )}
          onClick={() => fileInputRef.current?.click()}
        >
          <div className="flex flex-col items-center justify-center gap-2 h-full">
            <Upload className="w-8 h-8 text-muted-foreground" />
            <div className="text-sm text-muted-foreground">
              <span className="font-medium text-foreground">Click to upload</span> or drag and drop
            </div>
            <div className="text-xs text-muted-foreground">PNG, JPG, GIF up to 10MB</div>
          </div>
          <input ref={fileInputRef} type="file" accept="image/*" onChange={handleFileSelect} className="hidden" />
        </div>
      )}

      <div className="flex gap-2">
        <input
          type="text"
          value={value}
          onChange={(e) => handleUrlChange(e.target.value)}
          placeholder="Or paste image URL"
          className="flex h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-sm transition-colors file:border-0 file:bg-transparent file:text-sm file:font-medium placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring disabled:cursor-not-allowed disabled:opacity-50"
        />
      </div>
    </div>
  )
}
