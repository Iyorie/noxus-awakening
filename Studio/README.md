# Noxus Awakening for Roblox Studio

## Install

Insert **NoxusAwakening.rbxmx** under **StarterPlayer > StarterPlayerScripts** and press **Play**. The model includes the LocalScript, the supporting Luau modules and the artwork.

For the requireable model, insert **NoxusAwakening-Module.rbxmx** under **ReplicatedStorage** and run the following from a client LocalScript.

```luau
require(game:GetService("ReplicatedStorage"):WaitForChild("NoxusAwakening"))
```

## Play

Right Shift toggles the window, slash opens search, and Enter activates a selection. In Universe, drag to pan, scroll to zoom, and use the arrow keys or pagination to select a game. **Replay Intro** starts the animation again.

The **PlaybackSpeed** number attribute defaults to `1` for the time scale of the original HTML. The intro starts fading at 3.8 seconds and fades for 0.7 seconds.

## Artwork

The startup preloader prepares all images needed for the intro and first screen. The default image provider uses EditableImage. For a published experience, enable the applicable Mesh & Image API permissions or upload the PNGs through Asset Manager. To use an uploaded PNG, add a string attribute named **AssetId** containing the numeric image ID to the corresponding folder under **NoxusAwakening > Images**.

**Noxus-Intro.mp4** is a 60 fps capture from the original HTML at the reference viewport. When a Roblox-hosted video is available, set the model's **IntroVideoId** attribute to its numeric asset ID and leave **PlaybackSpeed** at `1`. The embedded Luau animation plays while the optional video loads.

## Source and visual fidelity

The Studio source includes the per-instance environment, timing curves and screen controls. The intro interpolates CSS motion sampled at 240 Hz over exported artwork. Native 2D projection, blur and compositing differ from Chromium, particularly when the mouse moves over the game cards. The captured intro video has a fixed aspect ratio. Studio renders the live interface at the player's viewport size.
