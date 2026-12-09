# Noxus Awakening for Roblox Studio

## Install

Insert NoxusAwakening.rbxmx from file under StarterPlayer > StarterPlayerScripts. Press Play. The LocalScript contains the environment, interface, catalog, and pixel data. No external HTTP requests run in game.

## GitHub loader

The standalone Luau entry point loads the interface, catalog, environment, and pixel data from this public repository. Run it in a client runtime that provides both `game:HttpGet` and `loadstring`. The Studio installation above uses the bundled model.

```luau
assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/Iyorie/noxus-awakening/refs/heads/main/Source/NoxusAwakening.client.luau")))()
```

## Artwork

The default image provider uses EditableImage. For a published experience, use its applicable Mesh & Image API permissions or upload the PNGs through Asset Manager. To use an uploaded PNG, open NoxusAwakening > Images > the matching folder and add a string attribute named AssetId containing the numeric image ID. You can mix providers image by image.

## Playback

The PlaybackSpeed number attribute on the LocalScript defaults to 1.12. Set it to 1 for the source intro timing. Right Shift toggles the window, slash opens search, and Enter activates the selection. In Universe, drag to pan, scroll to zoom, and use the arrow keys or pagination to select a game. Replay Intro restarts the sequence.

## Custom environment

Environment.luau constructs the per-instance environment passed into Interface.luau. It owns the input and render services, clock, animation speed, tween factory, connections, image provider and shared texture cache. To change those dependencies, edit the Environment ModuleScript inside the imported model.

## Fidelity

The intro uses 92 frames sampled from the original HTML at 24 fps. Frames are stored in 512 × 312 tiles. The header, settings, game artwork, and 16 detail panels incorporate browser-rendered PNGs. Roblox draws the interactive controls, search results, Universe map, animations, and moving statistics. Pointer-sensitive effects, text rendering, resizing, and transitions can differ from the browser. The source models activity locally and gives feedback messages for activation, copying and Discord. Music is a visual toggle; the supplied page has no soundtrack file.
