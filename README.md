# Noxus Awakening for Roblox Studio

## Install

Insert **NoxusAwakening.rbxmx** under **StarterPlayer > StarterPlayerScripts** and press **Play**. The model includes the LocalScript, its supporting modules, and the artwork.

For the requireable model, insert **NoxusAwakening-Module.rbxmx** under **ReplicatedStorage** and run this from a client LocalScript.

```luau
require(game:GetService("ReplicatedStorage"):WaitForChild("NoxusAwakening"))
```

## GitHub launcher

The existing launcher uses the same interface, higher-density artwork, and 104-texture background preloader as the Studio models. It needs a client runtime with the GitHub fetch and Luau loading functions used by the original entry point. Artwork downloads use 11 immutable data packs and are reused throughout a session. The first two packs supply the intro and opening screen.

```luau
assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/Iyorie/noxus-awakening/refs/heads/main/Source/NoxusAwakening.client.luau")))()
```

## Play

Drag the empty area of the title bar to move the window. The game stays visible around it, and the window keeps its position after minimizing.

Right Shift toggles the window, slash opens search, and Enter activates a selection. In Universe, drag to pan, scroll to zoom, and use the arrow keys or pagination to select a game. **Replay Intro** plays the animation again.

The **PlaybackSpeed** number attribute defaults to `1`. The intro starts fading at 3.8 seconds and fades for 0.7 seconds.

## Preloading

The intro starts as soon as its own artwork is ready. The first screen builds underneath it. All 104 bundled textures are then prepared in background batches, including the detail artwork, backgrounds, thumbnails, Universe panels, and settings. The player can navigate while this work runs. On clients that support static DataModel content, the loader prewarms those textures for reuse. The cache otherwise retains prepared pixel data and a bounded set of ready-to-use textures.

The ScreenGui exposes **AssetsPreloaded**, **AssetsTotal**, and **TexturesPrewarmed** attributes for troubleshooting. The first counts assets whose local data or hosted content is ready. The last counts successful static texture conversions.

The model uses EditableImage with embedded artwork by default. Published experiences require Roblox's Mesh & Image API setting. For hosted PNGs, add a string attribute named **AssetId** with the numeric asset ID to the corresponding folder under **NoxusAwakening > Images**. The preloader also submits configured hosted PNGs and the bundled UI sound to ContentProvider.

## Source and rendering

The PNGs include higher-density browser renders for the intro, headers, detail panels, artwork and Universe cards. The intro interpolates CSS motion sampled at 240 Hz. Native Roblox projection, blur, text and compositing still differ from Chromium.

**Noxus-Intro.mp4** contains the fixed 60 fps browser intro capture. For an optional Roblox-hosted copy, set **IntroVideoId** to the video asset ID and leave **PlaybackSpeed** at `1`. The embedded Luau intro starts immediately and continues while that optional video loads.
