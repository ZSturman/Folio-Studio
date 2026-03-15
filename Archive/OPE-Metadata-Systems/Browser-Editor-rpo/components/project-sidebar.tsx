"use client"

import type { Project } from "@/lib/types"
import { cn } from "@/lib/utils"
import { ScrollArea } from "@/components/ui/scroll-area"
import { Badge } from "@/components/ui/badge"
import { Star, Folder } from "lucide-react"

interface ProjectSidebarProps {
  projects: Project[]
  selectedProjectId: string | null
  onSelectProject: (id: string) => void
}

export function ProjectSidebar({ projects, selectedProjectId, onSelectProject }: ProjectSidebarProps) {
  return (
    <div className="w-80 border-r bg-card flex flex-col">
      <div className="p-4 border-b">
        <h2 className="font-semibold text-lg flex items-center gap-2">
          <Folder className="w-5 h-5" />
          Projects
        </h2>
        <p className="text-sm text-muted-foreground mt-1">{projects.length} total</p>
      </div>

      <ScrollArea className="flex-1">
        <div className="p-2">
          {projects.map((project) => (
            <button
              key={project.id}
              onClick={() => onSelectProject(project.id)}
              className={cn(
                "w-full text-left p-3 rounded-lg mb-1 transition-colors",
                "hover:bg-accent",
                selectedProjectId === project.id && "bg-accent border border-border",
              )}
            >
              <div className="flex items-start justify-between gap-2 mb-1">
                <h3 className="font-medium text-sm line-clamp-1">{project.title}</h3>
                {project.starred && <Star className="w-4 h-4 fill-amber-500 text-amber-500 flex-shrink-0" />}
              </div>

              <p className="text-xs text-muted-foreground line-clamp-2 mb-2">{project.summary}</p>

              <div className="flex items-center gap-2 flex-wrap">
                <Badge variant="secondary" className="text-xs">
                  {project.status}
                </Badge>
                {project.category && (
                  <Badge variant="outline" className="text-xs">
                    {project.category}
                  </Badge>
                )}
              </div>
            </button>
          ))}
        </div>
      </ScrollArea>
    </div>
  )
}
