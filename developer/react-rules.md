# React Rules

## Component Structure

- One component per file, filename matches component name in PascalCase (`Button.tsx` → `export function Button`)
- Split repetitive element codes into smaller components
- Before creating a new component, check existing ones — reuse first
- Group by feature, not by type

### Folder & index convention

Every non-trivial component lives in its own folder. The component logic goes in the **named file**, never in `index.ts(x)`. `index.ts` is a re-export barrel only — one line, no JSX.

```
components/
  KyronAiChat/
    KyronAiChat.tsx   ← component lives here, named export
    index.ts          ← re-export only: export { KyronAiChat } from './KyronAiChat'
    types.ts
    useKyronAiChat.ts
    AssistantAvatar.tsx
```

**Why this matters:**
- React DevTools and error stack traces show the real component name (not `index` or `default`)
- Code splitting and tree-shaking work on named exports — anonymous defaults in barrel files can defeat them
- `index.ts` (not `.tsx`) signals "no JSX here" — bundlers and humans can skip it safely
- Renaming the component is a single-file change; the public import path stays stable

## Logic & Hooks

- Extract any logic used more than once into a custom hook in /src/hooks/
- Name hooks descriptively: `useProductFilter`, not `useFilter`
- Keep components pure — side effects only inside useEffect or event handlers

## Props

- Always destructure props in the function signature
- Define prop types with TypeScript interfaces above the component
- Provide sensible defaults for optional props
- Never pass more than 4-5 props — if you need more, reconsider the design

## State Management

- Local state first (useState), lift up only when genuinely needed
- No prop drilling beyond 2 levels — use Context or a store
- Co-locate state as close as possible to where it is used
- Derive values from state rather than duplicating state

## Code Style

- Named exports only — no anonymous default exports
- Early returns for guard clauses — avoid deeply nested conditionals
- Descriptive variable names — avoid abbreviations unless universally known
- Always type async functions return values explicitly

## File Conventions

```
src/
  components/     ← reusable UI components
  hooks/          ← custom hooks
  pages/          ← route-level components
  context/        ← React context providers
  utils/          ← pure helper functions
  types/          ← shared TypeScript types
  styles/         ← global styles and tokens
```
