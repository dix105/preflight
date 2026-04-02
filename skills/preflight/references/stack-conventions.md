# Stack Conventions Reference

When preflight detects a stack, follow these conventions. Do NOT mix patterns from different frameworks.

---

## Next.js (App Router — v13.4+)

### Do
- Use `app/` directory with `page.tsx`, `layout.tsx`, `loading.tsx`, `error.tsx`
- Server Components by default, add `"use client"` only when needed
- Use `route.ts` for API routes in `app/api/`
- Use `next/navigation` (useRouter, useSearchParams, usePathname)
- Data fetching in Server Components (async components, no useEffect for initial data)
- Use `next/image` for images, `next/link` for navigation
- Metadata via `export const metadata` or `generateMetadata()`

### Don't
- Don't use `pages/` directory (that's Pages Router)
- Don't use `next/router` (that's Pages Router)
- Don't use `getServerSideProps` or `getStaticProps` (Pages Router)
- Don't wrap everything in `"use client"` — keep server components where possible
- Don't use `<a>` tags — use `<Link>`
- Don't fetch data in useEffect for initial page load

### File patterns
```
app/page.tsx                    → home page
app/dashboard/page.tsx          → /dashboard
app/dashboard/layout.tsx        → dashboard layout wrapper
app/api/users/route.ts          → GET/POST /api/users
app/dashboard/loading.tsx       → loading state
app/dashboard/error.tsx         → error boundary
```

---

## Next.js (Pages Router — legacy)

### Do
- Use `pages/` directory
- Use `getServerSideProps` / `getStaticProps` for data fetching
- Use `next/router` for navigation
- Use `_app.tsx` for global layout
- Use `pages/api/` for API routes

### Don't
- Don't mix with App Router patterns
- Don't use Server Components syntax

---

## React (Vite / CRA)

### Do
- Components in `src/components/`
- Use React Router (`react-router-dom`) for routing
- Custom hooks in `src/hooks/`
- State management: context, zustand, or tanstack-query
- Lazy loading with `React.lazy()` + `Suspense`

### Don't
- Don't use Next.js-specific features (Server Components, file-based routing)
- Don't fetch in components without a data fetching library (use tanstack-query)

---

## Express.js

### Do
- Route files in `src/routes/` or `routes/`
- Middleware in `src/middleware/`
- Controllers separate from routes
- Error handling middleware at the end of chain
- Use `express.Router()` for route modules

### Don't
- Don't put all routes in one file
- Don't mix business logic into route handlers
- Don't forget error middleware (`(err, req, res, next)`)

### File patterns
```
src/routes/users.ts             → /api/users routes
src/controllers/users.ts        → user business logic
src/middleware/auth.ts           → authentication middleware
src/models/user.ts              → user model/type
```

---

## Fastify

### Do
- Use plugin system for route registration
- Schema validation with JSON Schema or Zod
- Use `fastify.register()` for modular routes
- Decorators for shared functionality
- Hooks for lifecycle management

### Don't
- Don't use Express middleware patterns (different API)
- Don't skip schema validation
- Don't use `req/res` — it's `request/reply`

---

## Django

### Do
- Follow MTV pattern (Model-Template-View)
- URL patterns in `urls.py`, logic in `views.py`
- Models in `models.py`, one per app
- Use Django ORM — don't write raw SQL unless necessary
- Migrations: `python manage.py makemigrations` + `migrate`
- Use class-based views for complex logic, function views for simple endpoints

### Don't
- Don't edit migration files manually
- Don't skip `makemigrations` after model changes
- Don't put business logic in templates
- Don't import models at module level in `urls.py` (circular imports)

### File patterns
```
myapp/urls.py                   → URL routing
myapp/views.py                  → request handlers
myapp/models.py                 → database models
myapp/serializers.py            → DRF serializers
myapp/tests.py                  → tests
myapp/admin.py                  → admin panel config
```

---

## FastAPI

### Do
- Use type hints everywhere (they drive validation)
- Pydantic models for request/response schemas
- Dependency injection for shared logic
- Router modules with `APIRouter()`
- Async endpoints when doing I/O

### Don't
- Don't skip type hints — FastAPI depends on them
- Don't use Flask patterns (different paradigm)
- Don't forget `async` for I/O-bound endpoints

### File patterns
```
app/main.py                     → app entry, mount routers
app/routes/users.py             → user endpoints
app/schemas/user.py             → pydantic models
app/models/user.py              → ORM models
app/dependencies.py             → shared deps
```

---

## Go

### Do
- Package-based organization
- Interfaces for abstractions
- Error handling with explicit returns (`if err != nil`)
- Use `context.Context` for cancellation/timeouts
- Standard library first, dependencies second

### Don't
- Don't use `panic` for normal error handling
- Don't ignore returned errors
- Don't create deep package hierarchies
- Don't use init() unless absolutely necessary

### File patterns
```
cmd/server/main.go              → entry point
internal/handler/user.go        → HTTP handlers
internal/service/user.go        → business logic
internal/model/user.go          → data types
internal/repository/user.go     → data access
```

---

## Rust

### Do
- Module system: `mod.rs` or filename-based modules
- Error handling with `Result<T, E>` and `?` operator
- Use `thiserror` for custom errors, `anyhow` for application errors
- Derive traits: `Debug`, `Clone`, `Serialize`, `Deserialize`
- Lifetime annotations only when compiler requires them

### Don't
- Don't use `unwrap()` in production code — use `?` or handle errors
- Don't clone everything — understand ownership first
- Don't fight the borrow checker — redesign if needed

---

## Ruby on Rails

### Do
- MVC: Models, Views, Controllers
- RESTful routes with `resources`
- ActiveRecord for database
- Migrations for schema changes: `rails generate migration`
- Convention over configuration

### Don't
- Don't edit `schema.rb` manually
- Don't skip migrations
- Don't put queries in views
- Don't use raw SQL when ActiveRecord suffices

---

## General Rules (All Stacks)

1. **Check for existing utilities before writing new ones.** Search `utils/`, `helpers/`, `lib/`, `shared/`.
2. **Follow the project's existing patterns.** If they use tabs, use tabs. If they use single quotes, use single quotes.
3. **Check `.editorconfig`, `.prettierrc`, `.eslintrc`, `ruff.toml`** for style rules.
4. **Read existing tests** to understand expected behavior before changing logic.
5. **Check for environment variables** in `.env.example` — don't hardcode config values.
