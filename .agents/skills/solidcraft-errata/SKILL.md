---
name: solidcraft-errata
description: Read before using other SolidCraft skills for version-specific corrections to MCP tool discovery, batching, render cameras, exports and desktop connections.
---

# SolidCraft MCP errata

## Tool availability and commands

1. **`screenshot` works by name on both backends.** A raw MCP `tools/call` with
   `name: "screenshot"` and arguments `{"source":"model","view":"iso","width":160,"height":120}`
   returned an image on each. Default `tools/list` omitted it: 8 tools headless,
   14 with the desktop connected (the extra six are `assistant_*`). **Correction:
   the tool set is fixed at server start-up, not by the live backend.** A run
   whose server started before the app and later bridged to it still exposed only
   the 8 core tools (no `screenshot`, no `assistant_*`) while inspecting the
   desktop document and honoring saved-setup render cameras. If your client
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
   `get` and the job retained the supplied camera. On the bridge the override
   never reaches the job: use a saved render setup instead (item 10). Note the
   parameter shape is `{"camera": {target, yaw, pitch, distance, fov}}`; flat
   keys are refused (`unknown key 'yaw'` and the like).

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

## Batch expectations, render setups, parameter shapes

9. **A batch's `expect` compares against the whole design after the last
   step**, not the batch's increment. Observed: a 68-member stage with
   `expect {volume_mm3: 1990.553, bodies: 68}` measured `10268.246` / `340`
   bodies — the exact cumulative total over the previous stages, so the stage
   itself built perfectly. Give cumulative numbers; a mismatch is a tool error
   that names it, with the design kept as built.

10. **On the desktop bridge, saved render setups carry the camera into
    `render.start`.** After `render.settings.set {name, set:{camera:{…}}}`,
    `render.start {setup: name}` puts the saved camera in the job's
    `request.camera` (verified: target, yaw, pitch, distance and fov echoed
    exactly). The raw `render.camera.set` override never reaches the job
    (item 5). `render.start` accepts `setup`/`settings` although its published
    input union lists only the raster/raytrace options — check `engine.describe`
    or `render.preflight` for keys the union omits.

11. **Parameter shapes that error when guessed** (all refused by the batch
    param check before any step ran):
    - `construct.point.vertex`: `point` must be a GeoRef object —
      `{"point": [x,y,z]}` — a bare array is refused. This is the node system
      for lattices: `frame.member`'s `pairs` refuse fixed points ("Not a fixed
      point"), so draw nodes as named construction points and reference them
      `{"construct_point": name}`; up to 1000 pairs per feature; members become
      separate bodies, and `body_name` numbering continues across later
      features reusing the base name (a second `frame.member` with
      `body_name:"Chord"` starts at `Chord (65)`).
    - `sketch.finish`: takes no `sketch` key; it closes the sketch that
      `sketch.create` activated (`unknown key 'sketch'`).
    - `appearance.assign`: requires one of `bodies`, `faces` or `components`;
      omitting them ("all bodies") is refused — collect names first, e.g. from
      `measure {"summary": true}`.
