<!-- UX-13 PREVIEW DISCLAIMER -->

# Preview guidance

A preview covers only the behavior it exercises. It is not validation of:

- native Electron focus
- shortcuts
- native dialogs
- window sizing or scaling
- sidecar lifecycle

These checks are recorded as not performed until run in the shell.

## When to use the templates

Use them after gate G3, in an application whose UX run adopts previews. The harness installs nothing. The
application adds its own Storybook and Mock Service Worker (MSW) packages and decides their versions.

## Steps

1. Copy the files that you need into a preview path of the application profile, and remove the
   `.template` suffix.
2. Replace the placeholders below.
3. Replace the sample responses with representative ones, and keep at least one error case for each
   boundary.
4. Keep the disclaimer at the top of each file.
5. In the evidence of the run, list each check above as not performed, or cite its run in the shell.

## Placeholders

| Placeholder | Replace with | Used in |
| --- | --- | --- |
| `__COMPONENT__` | Name of the exported component; the story imports it from the file of the same name | `storybook-story.tsx` |
| `__ENDPOINT__` | URL of the HTTP request, as the component sends it | `msw-handlers.ts`, `sidecar-mock-adapter.ts` |

## Templates

| Template | Boundary | Notes |
| --- | --- | --- |
| `storybook-story.tsx.template` | Component | Component Story Format 3. The header shows the CSF4 form. Replace the framework package name. The `msw` parameter needs the `msw-storybook-addon` package. |
| `msw-handlers.ts.template` | HTTP | Success, empty, server-error, and network-error responses. The header lists both import forms. |
| `ipc-mock-adapter.ts.template` | Electron IPC | Mock of the typed `ElectronApi` on `window.electronAPI`. Change the interface to the channels of the application. |
| `sidecar-mock-adapter.ts.template` | Sidecar process | HTTP through MSW, and `simulateStart`, `simulateReady`, and `simulateCrash` for the lifecycle that the renderer sees. |

An application that is not an Electron application needs only the first two templates.
