# Island Power visual pack: setup (Godot 4.3+)

## 1. Copy the files
Unzip into your Godot project root so the paths are `res://scripts`, `res://shaders`, `res://data`. Your Three.js project is not touched.

## 2. Merge into project.godot
Close the project first. Add each line under its section; do not duplicate a section header.

    [application]
    run/max_fps=60

    [display]
    window/size/viewport_width=1280
    window/size/viewport_height=720
    window/stretch/mode="canvas_items"
    window/stretch/aspect="expand"
    window/handheld/orientation=4

    [rendering]
    renderer/rendering_method="mobile"
    renderer/rendering_method.mobile="mobile"
    textures/vram_compression/import_etc2_astc=true
    anti_aliasing/quality/msaa_3d=1
    lights_and_shadows/directional_shadow/size=2048
    lights_and_shadows/directional_shadow/size.mobile=1024
    lights_and_shadows/directional_shadow/soft_shadow_filter_quality.mobile=1

    [shader_globals]
    wind_strength={
    "type": "float",
    "value": 0.5
    }

In each 3D texture's Import tab choose Compress Mode: VRAM Compressed, mipmaps on.

## 3. Scene tree (scenes/island.tscn)

    Island (Node3D)            day_night.gd
      WorldEnvironment         new Environment resource
      Sun (DirectionalLight3D)
      Porch (OmniLight3D)      color #ffb866, range 9
      GridLight (OmniLight3D)  color #66ffd0, range 3
      Ocean (MeshInstance3D)   y = -0.5, Material Override: ocean shader
      Ground (MeshInstance3D)  terrain shader, paint vertex red for grass
      Grass1... (MultiMeshInstance3D) grass_chunk.gd, group "grass"
      Quality (Node)           quality.gd
      Player (CharacterBody3D)
        Camera3D
          Lantern (SpotLight3D) range 16, angle 40
          ToolHolder (Node3D)   tool_bob.gd

Assign every exported slot in the Inspector. Make one ShaderMaterial per shader. Give each `noise` slot a seamless NoiseTexture2D, `wave_normal` a seamless NoiseTexture2D with As Normal Map on, and `soil`, `grass`, `cells` your textures. The sky material goes in day_night's Sky Mat slot.

## 4. Smoke test
1. Add a Node3D with `smoke_test.gd`, assign the cable material, export a debug APK.
2. Run on the phone and keep still for 65 seconds. PASS/FAIL appears top left.
3. Repeat with `hour` at 12 and at 0, and `cloud` at 0 and 1, turning the camera toward the devices.
4. Placeholder boxes are far lighter than real models, so run it again once art is in.

If it fails: lower Quality first (render scale), then grass count, then shadow distance.
