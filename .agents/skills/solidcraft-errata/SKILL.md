---
name: solidcraft-errata
description: Read before using other SolidCraft skills for version-specific corrections to MCP tool discovery, batching, render cameras, exports and desktop connections.
---

# SolidCraft MCP errata

## Tool availability and commands

1. **`screenshot` works by name on both backends.** A raw MCP `tools/call` with
   `name: "screenshot"` and arguments `{"source":"model","view":"iso","width":160,"height":120}`
   returned an image on each. Default `tools/list` omitted it: 8 tools headless,
   14 with the desktop connected (the extra six are `assistant_*`). If your client
   exposes only listed tools, start the MCP server with `--all-tools`, or use
   the render/export workflow below to write a PNG.

2. **Send bridged `render.start` individually** with `call_command`. As a
   `batch` step it failed with `not run: native render preparation must be sent
   as an individual engine.execute request`. The same step succeeded headless.
   Both backends accepted `render.export` in a batch for a completed job.

3. **`solid.box` uses `length` (X), `width` (Y), `height` (Z).** Both backends
   rejected `width/depth/height` with `unknown key 'depth'` and a missing
   `length`. With `corner:[60,0,0]`, dimensions `30,20,10` measured from
   `[60,0,0]` to `[90,20,10]`, volume 6,000 mm³.

## Camera and render

4. **Check whether a fitted camera persists across calls.** On the box above,
   a batched `render.camera.fit` returned target `[75,10,5]` on both backends.
   On the desktop bridge the next `render.camera.get` returned `camera:null`,
   `explicit_view:false`; `render.start` still auto-framed the box. Headless,
   `get` returned the fitted camera with `explicit_view:true`. Target `[0,0,0]`
   and distance `200` were observed for the empty scene on both backends.

5. **For a custom view, verify `render.start` → `request.camera`.** In separate
   bridged calls, `render.camera.set` echoed target `[42,7,3]`, yaw `0.25`,
   pitch `0.15`, distance `350`, fov `0.7`. The next `get` returned no explicit
   view, and the job used `[75,10,5]`, yaw `−0.7854`, pitch `0.6155`, distance
   `53.7863`, fov `0` (orthographic). Angles here are radians. Headless, both
   `get` and the job retained the supplied camera.

6. **A successful export can be blank.** Both completed empty-scene jobs
   exported a 1024×768, single-colour PNG (4,937 bytes in this run); the
   fitted box images had 19 colours. File size is not a blank-image test.
   Compare hashes to a known empty render with identical settings, or inspect
   the pixels; view the image to check framing.

7. **Bind the export to the job on both backends.** `render.start` returned
   `progress.phase:"queued"` with a `job` object. On the bridge an immediate
   unqualified export after starting the box job returned the **previous empty
   frame**; headless also returned an older job. Keep the full `job` object
   (`session`, `serial`, `generation`), call `render.status` with `{"job":…}`
   until `progress.phase` is `completed` or the job fails, then on success call
   `render.export` with `{"job":…,"path":"…/model.png"}`. Check `frame.job` in
   the export reply against the requested job.

## Session and app bridging

8. **Use a live `inspect_design` call to check the connection.** With the
   desktop port closed, both `--connect` and default startup directed to that
   port returned `no SolidCraft app is listening` on inspection. Neither
   silently supplied a headless design. With the port open, inspection
   returned the desktop document, with no `backend` field. The initialization
   `Backend:` text mentioned the app was not running even in a session that
   successfully inspected it. `--headless` explicitly identified an in-process
   session at initialization and worked without a reply footer. Do not infer
   the live backend from a missing footer.
