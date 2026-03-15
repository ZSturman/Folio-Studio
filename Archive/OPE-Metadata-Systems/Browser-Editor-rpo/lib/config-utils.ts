import { Project, ProjectConfiguration } from "./types"


export function extractConfigFromProjects(projects: Project[]): ProjectConfiguration {
  const domains = new Set<string>()
  const domainCategories: Record<string, Set<string>> = {}
  const statuses = new Set<string>()
  const statusSubstatuses: Record<string, Set<string>> = {}
  const visibilityOptions = new Set<string>()

  projects.forEach((project) => {
    // Extract domains
    if (project.domain) {
      domains.add(project.domain)

      // Extract categories for each domain
      if (project.category) {
        if (!domainCategories[project.domain]) {
          domainCategories[project.domain] = new Set()
        }
        domainCategories[project.domain].add(project.category)
      }
    }

    // Extract statuses
    if (project.status) {
      statuses.add(project.status)

      // Extract substatuses for each status
      if (project.subStatus) {
        if (!statusSubstatuses[project.status]) {
          statusSubstatuses[project.status] = new Set()
        }
        statusSubstatuses[project.status].add(project.subStatus)
      }
    }

    // Extract visibility options
    if (project.visibility) {
      visibilityOptions.add(project.visibility)
    }
  })

  return {
    domains: Array.from(domains).sort(),
    domainCategories: Object.fromEntries(
      Object.entries(domainCategories).map(([domain, categories]) => [domain, Array.from(categories).sort()]),
    ),
    statuses: Array.from(statuses).sort(),
    statusSubstatuses: Object.fromEntries(
      Object.entries(statusSubstatuses).map(([status, substatuses]) => [status, Array.from(substatuses).sort()]),
    ),
    visibilityOptions: Array.from(visibilityOptions).sort(),
  }
}

export function mergeConfigurations(
  existing: ProjectConfiguration,
  newConfig: ProjectConfiguration,
): ProjectConfiguration {
  const mergedDomainCategories = { ...existing.domainCategories }
  Object.entries(newConfig.domainCategories).forEach(([domain, categories]) => {
    if (mergedDomainCategories[domain]) {
      mergedDomainCategories[domain] = Array.from(new Set([...mergedDomainCategories[domain], ...categories])).sort()
    } else {
      mergedDomainCategories[domain] = categories
    }
  })

  const mergedStatusSubstatuses = { ...existing.statusSubstatuses }
  Object.entries(newConfig.statusSubstatuses).forEach(([status, substatuses]) => {
    if (mergedStatusSubstatuses[status]) {
      mergedStatusSubstatuses[status] = Array.from(new Set([...mergedStatusSubstatuses[status], ...substatuses])).sort()
    } else {
      mergedStatusSubstatuses[status] = substatuses
    }
  })

  return {
    domains: Array.from(new Set([...existing.domains, ...newConfig.domains])).sort(),
    domainCategories: mergedDomainCategories,
    statuses: Array.from(new Set([...existing.statuses, ...newConfig.statuses])).sort(),
    statusSubstatuses: mergedStatusSubstatuses,
    visibilityOptions: Array.from(new Set([...existing.visibilityOptions, ...newConfig.visibilityOptions])).sort(),
  }
}

export function getAllTagsFromProjects(projects: Project[]): string[] {
  const tags = new Set<string>()
  projects.forEach((project) => {
    project.tags?.forEach((tag) => tags.add(tag))
  })
  return Array.from(tags).sort()
}

export function getAllGenresFromProjects(projects: Project[]): string[] {
  const genres = new Set<string>()
  projects.forEach((project) => {
    project.genres?.forEach((genre) => genres.add(genre))
  })
  return Array.from(genres).sort()
}

export function getAllTopicsFromProjects(projects: Project[]): string[] {
  const topics = new Set<string>()
  projects.forEach((project) => {
    project.topics?.forEach((topic) => topics.add(topic))
  })
  return Array.from(topics).sort()
}

export function getAllMediumsFromProjects(projects: Project[]): string[] {
  const mediums = new Set<string>()
  projects.forEach((project) => {
    project.mediums?.forEach((medium) => mediums.add(medium))
  })
  return Array.from(mediums).sort()
}
