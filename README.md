# Mesh Tri Count plugin

A small Roblox Studio dock widget that shows the triangle count for selected `MeshPart` objects. Selecting a `Model` counts its descendant meshes; selecting several objects adds their counts together.

## Install

1. Open Roblox Studio and create a temporary `Script` under `ServerStorage`.
2. Copy the contents of `MeshTriCount.plugin.lua` into that Script.
3. Select the Script in Explorer, then choose **Plugins > Save as Local Plugin**.
4. Remove the temporary Script from `ServerStorage` after Studio saves the local plugin.
5. Open **Mesh Tri Count** from the **Mesh Stats** toolbar.

## Notes

The plugin reads source mesh faces with `AssetService:CreateEditableMeshAsync` and triangulates quads before counting. Roblox requires **Allow Mesh / Image APIs** in Studio's Experience Settings under **Security**, and the mesh must be owned by or shared with the signed-in Studio user or the experience owner. If Studio cannot load a mesh, the widget shows an error instead of a count.

The displayed value is the source mesh triangle total. It does not report Roblox's simplified collision geometry or rendered level-of-detail triangle count.
