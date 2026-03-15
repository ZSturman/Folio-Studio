export type ResourceType = string

export interface Resource {
  id?: string
  type: ResourceType
  label: string
  url: string
}

export type CollectionItemType = "image" | "video" | "3d-model" | "game" | "text" | "audio" | "url-link"

export type CollectionItem = {
  id: string
  path: string
  label?: string
  summary?: string
  thumbnail?: string
  resources?: Resource[]
  type: CollectionItemType
  loop?: boolean
  autoPlay?: boolean
}

export interface Project {
  id: string
  domain: string
  category?: string
  mediums?: string[]
  status: string
  subStatus?: string
  title: string
  summary: string
  description?: string
  story?: string
  images?: {
    directory?: string
    banner?: string
    iconCircle?: string
    iconSquare?: string
    posterLandscape?: string
    posterPortrait?: string
    thumbnail?: string
    [k: string]: string | undefined
  }
  thumbnail?: string
  visibility: string
  starred?: boolean
  tags?: string[]
  resources?: Resource[]
  createdAt: string
  updatedAt: string
  reviewed?: string
  metadata?: Record<string, unknown>
  subtitle?: string
  genres?: string[]
  topics?: string[]
  details?: Array<{ label: string; value: string }>
  collection?: {
    items?: CollectionItem[]
    thumbnails?: string
    updatedAt?: string
  }
  requiresFollowUp?: boolean
}

export interface ProjectConfiguration {
  domains: string[]
  domainCategories: Record<string, string[]>
  statuses: string[]
  statusSubstatuses: Record<string, string[]>
  visibilityOptions: string[]
}
