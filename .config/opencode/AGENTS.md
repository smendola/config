<!-- context7 -->
Use Context7 MCP to fetch current documentation whenever the user asks about a library, framework, SDK, API, CLI tool, or cloud service -- even well-known ones like React, Next.js, Prisma, Express, Tailwind, Django, or Spring Boot. This includes API syntax, configuration, version migration, library-specific debugging, setup instructions, and CLI tool usage. Use even when you think you know the answer -- your training data may not reflect recent changes. Prefer this over web search for library docs.

Do not use for: refactoring, writing scripts from scratch, debugging business logic, code review, or general programming concepts.

## Steps

1. Always start with `resolve-library-id` using the library name and the user's question, unless the user provides an exact library ID in `/org/project` format
2. Pick the best match (ID format: `/org/project`) by: exact name match, description relevance, code snippet count, source reputation (High/Medium preferred), and benchmark score (higher is better). If results don't look right, try alternate names or queries (e.g., "next.js" not "nextjs", or rephrase the question). Use version-specific IDs when the user mentions a version
3. `query-docs` with the selected library ID and the user's full question (not single words)
4. Answer using the fetched docs
<!-- context7 -->

## Self-attribution

Use an OC tag to identify the session. Set it in the shell where it will be used:

```sh
OC_TAG="OC:${HOST:-$(hostname)}:${USER:-$(id -un)}:${OPENCODE_SESSION_ID:?missing OpenCode session ID}"
```

For substantial coding or configuration work spanning many user turns (say > 10),
record the tag in Asana or `AI_SESSIONS.txt` as described below.

### With associated Asana task

When you are working on an Asana task (provided by user), add session-identifying info to the Asana task description
If there is no known Asana task, first ask the user if there is an Asana task that has not yet been revealed.

Add an H1 named "AI Session(s)" to the description of the asana task (unless a similarly, not necessarily identical, heading is already present).
Under that, append the OC tag on its own line.
Wrap it in backticks so it gets displayed specially in Asana.

### Without associated Asana task:

If there is no Asana task, create or append a file at the root of the project like this:

{PROJ_ROOT}/AI_SESSIONS.txt

Into this file append a line like this:
{OC_TAG} - **terse** comment about what was done

Git add/commit the file along with others pertaining to the work, if asked to commit.

### In GIT commits

Include the `AI-Session` trailer on every commit for which the agent did coding work, regardless of session length. Omit it for purely non-code work, such as a conflict-free merge where the agent wrote no code.

```sh
git commit --trailer "AI-Session=${OC_TAG:?set OC_TAG first}"
```

### MISC

Always use $(nproc) parallel jobs when running something that supports parallelism.

