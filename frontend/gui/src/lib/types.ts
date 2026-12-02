export type PropertyType = 'number' | 'text'

export type TabId = 'schema' | 'characters' | 'queries'

export interface Named {
  name: string
}

export interface PropertyDef extends Named {
  type: PropertyType
}

export interface RoleDef extends Named {
  /** Grupos en los que este rol es principal (obligatorio). */
  principalGroups: string[]
}

export interface CharacterProperty extends Named {
  type: PropertyType
  values: PropertyValue[]
}

export interface CharacterRelationship {
  type: string
  other: string
}

export interface Character extends Named {
  groups: Named[]
  roles: Named[]
  properties: CharacterProperty[]
  relationships: CharacterRelationship[]
}

export interface UniverseState {
  name: string
  properties: PropertyDef[]
  roles: RoleDef[]
  groups: Named[]
  relationshipTypes: Named[]
  characters: Character[]
}

export interface UniversesInfo {
  memory: string[]
  disk: string[]
  active: string
}

export interface ApiOk {
  ok: boolean
  name?: string
}

export type PropertyValue = string | number

export type QueryPayload =
  | { type: 'belongs'; character: string; group: string }
  | { type: 'total'; group: string; property: string }
  | { type: 'shared'; a: string; b: string; property: string }
  | { type: 'roles'; group: string }
  | { type: 'ranking'; property: string }
  | { type: 'count'; group: string; property: string; value: PropertyValue }
  | { type: 'relationships'; relationship: string; groupA: string; groupB: string }

export interface BelongsResult {
  result: boolean
}

export interface TotalResult {
  total: number
}

export interface SharedResult {
  values: PropertyValue[]
}

export interface RolesResult {
  principal: string[]
  missing: string[]
}

export interface RankingEntry {
  character: string
  value: number
}

export interface RankingResult {
  ranking: RankingEntry[]
}

export interface CountResult {
  count: number
  members: string[]
}

export interface ConflictPair {
  a: string
  b: string
}

export interface ConflictsResult {
  pairs: ConflictPair[]
}

export type QueryResult =
  | BelongsResult
  | TotalResult
  | SharedResult
  | RolesResult
  | RankingResult
  | CountResult
  | ConflictsResult
