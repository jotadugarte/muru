# Design handoff — Müru (Pending #6)

Static **PNG** screenshots (one per screen/state) plus a **PDF catalog** with short Spanish descriptions for an external designer.

## Important

The caregiver mobile app is a set of **flow Homes** (Cimientos, Primer producto, Salud, Incidencias, Tareas, Historial, Gastos, Servicios, soft-gate), **not** one navigable shell. `apps/mobile` `main` opens Primer producto only. Completeness for design means the **ScreenCatalog**, not missing IA.

Admin is Flutter Web `apps/admin` (login + plan catalog editor). Ops UI may stay English.

PNG frames are **no-polish layout wireframes** keyed to each ScreenCatalog entry (module / state / locale). Each frame mirrors the real flow Home structure: app bar title, form fields, chips, lists, switches, and primary/secondary CTAs — so a designer can redesign from spatial layout, not tag soup. Drawn with the Dart `image` package because Flutter `toImage` works on this agent VM but PNG encode hangs; wireframes stay faithful to `IncidentsHome`, `PrimerProductoHome`, admin catalog, etc.

## Layout

| Path | Contents |
|:-----|:---------|
| `png/` | `mobile\|module\|state\|locale.png` and `admin\|surface\|state\|locale.png` |
| `muru-design-handoff.pdf` | All capturable images + short ES descriptions |
| This README | Index / framing |

## Locales

- Full inventory captured in **es**
- Representative **en** subset: Primer, Salud, Incidents, CareTasks, soft-gate, admin login

## States

happy / empty / error (plus incidents feeding-prompt and services no-marketplace stub). Inexpressible cells are marked `n/a` in `ScreenCatalog` and omitted from capture.

## Mirror

Copy this folder to the Project store `media/design-handoff/` when packaging for the designer.

## Generate

From `apps/mobile`:

```bash
cd apps/mobile && flutter test test/design_handoff/
```

PNG + PDF tests write under `docs/design-handoff/`. Mirror to Project store `media/design-handoff/`.
