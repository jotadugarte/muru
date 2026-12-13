# Design handoff — Müru (Pending #6)

Static **PNG** screenshots (one per screen/state) plus a **PDF catalog** with short Spanish descriptions for an external designer.

## Important

The caregiver mobile app is a set of **flow Homes** (Cimientos, Primer producto, Salud, Incidencias, Tareas, Historial, Gastos, Servicios, soft-gate), **not** one navigable shell. `apps/mobile` `main` opens Primer producto only. Completeness for design means the **ScreenCatalog**, not missing IA.

Admin is Flutter Web `apps/admin` (login + plan catalog editor). Ops UI may stay English.

PNG frames are **no-polish layout placeholders** for designer **Ñata**, keyed to each ScreenCatalog entry (module / state / locale). Each frame must be identifiable as a real screen:

- App bar title + purpose strip (e.g. “Pantalla: crear incidencia”)
- Form fields, chips, lists, switches
- Primary / secondary CTAs
- Bottom nav (mobile)
- **Error states:** obvious error card with plain-language failure + **Reintentar / Cerrar**
- **Empty states:** empty card with title + next step

Drawn with the Dart `image` package because Flutter `toImage` works on this agent VM but PNG encode hangs; layouts stay faithful to flow Homes (`IncidentsHome`, `PrimerProductoHome`, admin catalog, etc.).

PDF descriptions (Spanish) explain what the screen does, which parts it has, how to design it, and for errors what failed and what the user can do.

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
