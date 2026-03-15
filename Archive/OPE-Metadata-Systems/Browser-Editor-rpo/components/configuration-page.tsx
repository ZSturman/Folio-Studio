"use client"

import type { ProjectConfiguration } from "@/lib/types"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Label } from "@/components/ui/label"
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Plus, X } from "lucide-react"
import { useState } from "react"

interface ConfigurationPageProps {
  config: ProjectConfiguration
  onUpdate: (config: ProjectConfiguration) => void
}

export function ConfigurationPage({ config, onUpdate }: ConfigurationPageProps) {
  const [newDomain, setNewDomain] = useState("")
  const [newCategory, setNewCategory] = useState("")
  const [selectedDomainForCategory, setSelectedDomainForCategory] = useState<string>("")
  const [newStatus, setNewStatus] = useState("")
  const [newSubstatus, setNewSubstatus] = useState("")
  const [selectedStatusForSubstatus, setSelectedStatusForSubstatus] = useState<string>("")
  const [newVisibility, setNewVisibility] = useState("")

  const addDomain = () => {
    if (newDomain.trim() && !config.domains.includes(newDomain.trim())) {
      onUpdate({
        ...config,
        domains: [...config.domains, newDomain.trim()].sort(),
      })
      setNewDomain("")
    }
  }

  const removeDomain = (domain: string) => {
    const newDomainCategories = { ...config.domainCategories }
    delete newDomainCategories[domain]
    onUpdate({
      ...config,
      domains: config.domains.filter((d) => d !== domain),
      domainCategories: newDomainCategories,
    })
  }

  const addCategory = () => {
    if (newCategory.trim() && selectedDomainForCategory) {
      const existingCategories = config.domainCategories[selectedDomainForCategory] || []
      if (!existingCategories.includes(newCategory.trim())) {
        onUpdate({
          ...config,
          domainCategories: {
            ...config.domainCategories,
            [selectedDomainForCategory]: [...existingCategories, newCategory.trim()].sort(),
          },
        })
        setNewCategory("")
      }
    }
  }

  const removeCategory = (domain: string, category: string) => {
    const categories = config.domainCategories[domain] || []
    onUpdate({
      ...config,
      domainCategories: {
        ...config.domainCategories,
        [domain]: categories.filter((c) => c !== category),
      },
    })
  }

  const addStatus = () => {
    if (newStatus.trim() && !config.statuses.includes(newStatus.trim())) {
      onUpdate({
        ...config,
        statuses: [...config.statuses, newStatus.trim()].sort(),
      })
      setNewStatus("")
    }
  }

  const removeStatus = (status: string) => {
    const newStatusSubstatuses = { ...config.statusSubstatuses }
    delete newStatusSubstatuses[status]
    onUpdate({
      ...config,
      statuses: config.statuses.filter((s) => s !== status),
      statusSubstatuses: newStatusSubstatuses,
    })
  }

  const addSubstatus = () => {
    if (newSubstatus.trim() && selectedStatusForSubstatus) {
      const existingSubstatuses = config.statusSubstatuses[selectedStatusForSubstatus] || []
      if (!existingSubstatuses.includes(newSubstatus.trim())) {
        onUpdate({
          ...config,
          statusSubstatuses: {
            ...config.statusSubstatuses,
            [selectedStatusForSubstatus]: [...existingSubstatuses, newSubstatus.trim()].sort(),
          },
        })
        setNewSubstatus("")
      }
    }
  }

  const removeSubstatus = (status: string, substatus: string) => {
    const substatuses = config.statusSubstatuses[status] || []
    onUpdate({
      ...config,
      statusSubstatuses: {
        ...config.statusSubstatuses,
        [status]: substatuses.filter((s) => s !== substatus),
      },
    })
  }

  const addVisibility = () => {
    if (newVisibility.trim() && !config.visibilityOptions.includes(newVisibility.trim())) {
      onUpdate({
        ...config,
        visibilityOptions: [...config.visibilityOptions, newVisibility.trim()].sort(),
      })
      setNewVisibility("")
    }
  }

  const removeVisibility = (visibility: string) => {
    onUpdate({
      ...config,
      visibilityOptions: config.visibilityOptions.filter((v) => v !== visibility),
    })
  }

  return (
    <div className="p-6 max-w-5xl mx-auto space-y-6">
      <div>
        <h1 className="text-3xl font-bold">Configuration</h1>
        <p className="text-muted-foreground mt-2">
          Manage global options for domains, categories, statuses, and visibility
        </p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Domains</CardTitle>
          <CardDescription>Define available project domains</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-2">
            <Input
              value={newDomain}
              onChange={(e) => setNewDomain(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && addDomain()}
              placeholder="Add new domain"
            />
            <Button onClick={addDomain} size="sm">
              <Plus className="w-4 h-4 mr-2" />
              Add Domain
            </Button>
          </div>
          <div className="flex flex-wrap gap-2">
            {config.domains.map((domain) => (
              <Badge key={domain} variant="default" className="gap-1">
                {domain}
                <button onClick={() => removeDomain(domain)} className="hover:text-destructive">
                  <X className="w-3 h-3" />
                </button>
              </Badge>
            ))}
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Domain Categories</CardTitle>
          <CardDescription>Define categories for each domain</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-2">
            <select
              value={selectedDomainForCategory}
              onChange={(e) => setSelectedDomainForCategory(e.target.value)}
              className="flex h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-sm transition-colors"
            >
              <option value="">Select domain</option>
              {config.domains.map((domain) => (
                <option key={domain} value={domain}>
                  {domain}
                </option>
              ))}
            </select>
            <Input
              value={newCategory}
              onChange={(e) => setNewCategory(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && addCategory()}
              placeholder="Add category"
              disabled={!selectedDomainForCategory}
            />
            <Button onClick={addCategory} size="sm" disabled={!selectedDomainForCategory}>
              <Plus className="w-4 h-4 mr-2" />
              Add
            </Button>
          </div>

          <div className="space-y-3">
            {config.domains.map((domain) => {
              const categories = config.domainCategories[domain] || []
              if (categories.length === 0) return null
              return (
                <div key={domain} className="space-y-2">
                  <Label className="text-sm font-medium">{domain}</Label>
                  <div className="flex flex-wrap gap-2">
                    {categories.map((category) => (
                      <Badge key={category} variant="secondary" className="gap-1">
                        {category}
                        <button onClick={() => removeCategory(domain, category)} className="hover:text-destructive">
                          <X className="w-3 h-3" />
                        </button>
                      </Badge>
                    ))}
                  </div>
                </div>
              )
            })}
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Statuses</CardTitle>
          <CardDescription>Define available project statuses</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-2">
            <Input
              value={newStatus}
              onChange={(e) => setNewStatus(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && addStatus()}
              placeholder="Add new status"
            />
            <Button onClick={addStatus} size="sm">
              <Plus className="w-4 h-4 mr-2" />
              Add Status
            </Button>
          </div>
          <div className="flex flex-wrap gap-2">
            {config.statuses.map((status) => (
              <Badge key={status} variant="default" className="gap-1">
                {status}
                <button onClick={() => removeStatus(status)} className="hover:text-destructive">
                  <X className="w-3 h-3" />
                </button>
              </Badge>
            ))}
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Status Substatuses</CardTitle>
          <CardDescription>Define substatuses for each status</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-2">
            <select
              value={selectedStatusForSubstatus}
              onChange={(e) => setSelectedStatusForSubstatus(e.target.value)}
              className="flex h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-sm transition-colors"
            >
              <option value="">Select status</option>
              {config.statuses.map((status) => (
                <option key={status} value={status}>
                  {status}
                </option>
              ))}
            </select>
            <Input
              value={newSubstatus}
              onChange={(e) => setNewSubstatus(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && addSubstatus()}
              placeholder="Add substatus"
              disabled={!selectedStatusForSubstatus}
            />
            <Button onClick={addSubstatus} size="sm" disabled={!selectedStatusForSubstatus}>
              <Plus className="w-4 h-4 mr-2" />
              Add
            </Button>
          </div>

          <div className="space-y-3">
            {config.statuses.map((status) => {
              const substatuses = config.statusSubstatuses[status] || []
              if (substatuses.length === 0) return null
              return (
                <div key={status} className="space-y-2">
                  <Label className="text-sm font-medium">{status}</Label>
                  <div className="flex flex-wrap gap-2">
                    {substatuses.map((substatus) => (
                      <Badge key={substatus} variant="secondary" className="gap-1">
                        {substatus}
                        <button onClick={() => removeSubstatus(status, substatus)} className="hover:text-destructive">
                          <X className="w-3 h-3" />
                        </button>
                      </Badge>
                    ))}
                  </div>
                </div>
              )
            })}
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Visibility Options</CardTitle>
          <CardDescription>Define available visibility settings</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex gap-2">
            <Input
              value={newVisibility}
              onChange={(e) => setNewVisibility(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && addVisibility()}
              placeholder="Add visibility option"
            />
            <Button onClick={addVisibility} size="sm">
              <Plus className="w-4 h-4 mr-2" />
              Add Option
            </Button>
          </div>
          <div className="flex flex-wrap gap-2">
            {config.visibilityOptions.map((visibility) => (
              <Badge key={visibility} variant="default" className="gap-1">
                {visibility}
                <button onClick={() => removeVisibility(visibility)} className="hover:text-destructive">
                  <X className="w-3 h-3" />
                </button>
              </Badge>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
