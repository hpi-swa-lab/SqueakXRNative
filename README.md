[![create-release](https://github.com/hpi-swa-lab/SqueakXRNative/actions/workflows/create-release.yml/badge.svg)](https://github.com/hpi-swa-lab/SqueakXRNative/actions/workflows/create-release.yml)

# SqueakXR

SqueakXR provides a XR interface for the [Squeak/Smalltalk](squeak.org) programming environment.

Supported on Meta Quest headsets and SteamVR on Windows.

![Screenshot](images/screenshot2.jpg)

## How to use

### Meta Quest / Android

#### Prerequisites

1. Set up a Meta Quest headset with developer mode. See [Meta Docs](https://developers.meta.com/horizon/documentation/native/android/mobile-device-setup/). Run `adb devices` to verify that it is available. If not, you may have to confirm a dialog within the headset.
2. Download [Android Studio](https://developer.android.com/studio)
3. Install [glslang](https://github.com/khronosGroup/glslang) and [SPIRV-cross](https://github.com/khronosgroup/spirv-cross).
4. Clone this repository.

#### Prepare the Squeak image

*Alternatively, you can grab an image [from the releases](https://github.com/hpi-swa-lab/SqueakXRNative/releases).*

1. Use a trunk image or download it from https://files.squeak.org/trunk/. The last tested version is `Squeak6.1alpha-23704-64bit`.
2. Install dependencies by running:

```
Metacello new
    configuration: 'FFI';
    load.
Installer ss project: 'OSProcess'; install: 'OSProcess'.
Installer ss project: 'CommandShell'; install: 'CommandShell'.
Metacello new
    baseline: '3DTransform';
    repository: 'github://hpi-swa-lab/squeak-graphics-opengl:main/3DTransform/src/';
    load.
```
3. Using a Git client like [this](https://github.com/hpi-swa/git-s), open this repository and load it.
4. Run `SRShader transpileAll`.
5. Save the image.

#### Compile and install the app

1. Open the android/ directory with Android Studio
2. Create a directory called `assets` in android/app/src/main. Copy the `SqueakV60.sources` file you downloaded with the Squeak image into it.
3. Connect your headset and select it.
4. Run the app.

##### Command line (Linux)

Requires JDK 17 or 21 (newer JDKs fail with a `jlink` / `JdkImageTransform` error) and an Android SDK with the NDK and CMake installed. Point Gradle at the SDK via `android/local.properties` (`sdk.dir=/path/to/Android/Sdk`). Then, from `android/`:

```
./gradlew assembleDebug   # build only (no device/adb needed; safe for CI)
./gradlew installDebug    # build and deploy to a connected headset
```

The build only targets `arm64-v8a` (the Quest ABI). Run `run-setup.sh` (`adb reverse tcp:8080 tcp:8080`) before launching the app, either manually or as part of your run configuration; it needs a single device connected and `adb` on `PATH`.

###### WSL

On WSL the headset is attached to Windows over USB, so the Linux `adb` cannot see it, and Gradle's own `installDebug` (which uses the Linux `adb`) will not deploy. Use the Windows `adb.exe` instead. With `adb.exe` on `PATH`, run:

```
./install-wsl.sh    # build and install
./run-setup.sh      # set up the runtime port forward (adb reverse), when needed
```

`install-wsl.sh` only builds and installs. The port forward is a separate, runtime concern handled by `run-setup.sh`, which auto-detects WSL and uses `adb.exe`.

#### Launch SqueakXR

1. Launch the SqueakXR app on the headset.
2. If no image is available, load one in the 'Manage Images' menu; 'Select...' lists the images the server offers, newest first. By default, you can serve images over http from a connected device on port 8080. Make sure that the endpoint is visible on the headset; you may have to reverse forward the port with `adb reverse tcp:8080 tcp:8080`. Also see 'Automatically fetching images' below.
3. Select the image in the main screen.
4. Click the 'Reset image' button. You only have to do this once after installing the app.
5. Hit launch.

##### Automatically fetching images

If the option 'Fetch image from remote on launch' is enabled, the launcher will automatically load and replace the currently selected squeak image from the endpoint specified under 'Manage images'.
By default, it will attempt to load the image from `http://localhost:8080`.
If you connect the headset to another machine (e.g. your development device), you can serve it from there by running `adb reverse tcp:8080 tcp:8080` (or `run-setup.sh`).

### Windows, Linux, macOS

On desktop, SqueakXR runs in a regular Squeak VM that loads the `squeakxrnative` shared library. Make sure you have an up-to-date version of Squeak.

#### Prerequisites

- CMake 3.22.1 or newer and a C/C++ compiler (MSVC, GCC/Clang or Xcode command line tools).
- raylib, rlOpenXR, GLFW and Jolt Physics are fetched and built automatically during the CMake configure step.
- **Linux only**: the GLFW build needs the X11/Wayland headers, e.g. on Debian/Ubuntu: `sudo apt install libwayland-dev libxkbcommon-dev xorg-dev`.

#### Compile the library

Run from the repository root:

```
cmake -DENABLE_RLOPENXR=OFF -S desktop -B build
cmake --build build
```

This produces `libsqueakxrnative.dylib` (macOS), `libsqueakxrnative.so` (Linux) or `squeakxrnative.dll` (Windows) in `build/`.

`ENABLE_RLOPENXR` controls OpenXR support and defaults to `ON`:

- **Without OpenXR (flat only)**: pass `-DENABLE_RLOPENXR=OFF` as above. This is the only option on macOS, which has no OpenXR runtime and only supports OpenGL up to 4.1.
- **With OpenXR**: omit the flag (or pass `-DENABLE_RLOPENXR=ON`). This requests OpenGL 4.3, which SteamVR needs.

The option is cached in `build/`. When switching between the two, delete the `build/` directory first.

To check the native physics code without Squeak, run `cmake --build build --target physicscheck` and then `build/physics/physicscheck` (in a subdirectory for the configuration on Windows).

#### Install the library

Ensure that the library is available to Squeak by copying it to the correct location.

**Windows**: Next to the exe.

**Linux**: In the bin/ folder.

**macOS**: In the Resources folder of the package. You may have to rename library from `libsqueakxrnative.dylib` to `squeakxrnative`.

## Usage Guide

*This section is work-in-progress.*

### Running the 3D world

The 3D interface ('World') can be started by creating an instance of `SRWorld` and calling `start` on it. 

```
world := SRWorld.
world start.
```

Worlds that are running will persist when saving the image.
They will automatically resume running when the image starts.

If you launch SqueakXR on a headset and no world is currently running in the image, a new SRWorld instance will be started automatically.

You get the current XRWorld with `Object>>currentXRWorld`.

### API Overview

The base class for 3D objects is `SRObject`.

Every 3D object in a world is organized as a [scene graph](https://en.wikipedia.org/wiki/Scene_graph), the root of which is the respective `SRWorld`.

#### Scene Hierarchy

A `SRObject` may have further `SRObject`s as children.

Call `addChild:` and `removeChild:` to add and remove children from an object respectively. You can add multiple children with `addChildren:`.

You can get a list of an objects children with `children` and a list of an object's descendants with `allDescendants`.

#### Transforms: Translation, Rotation, and Scale

Each `SRObject` has a local and a global transformation.
The latter is the local transformation of the object combined with the local transformation of each ancestor.
This means that each `SRObject` effectively inherits the transform of its parent.
If you e.g. translate an object, all of its descendants will be translated by the same amount.

Every object has a translation (position), rotation, and scale.
The local value for each object's transform can be accessed with the respective accessors (`translation`, `translation:`, `rotation`, `rotation:`, `scale`, `scale:`).
The entire transform can also be accessed at once with `transform` and `transform:`.
Global values can be accessed by prepending the accessors with `global`; using this, you can directly change the transform of an object in world space.

Related objects:
- `Vector3` for translation and scale; can be quickly instantiated with the `@` syntax, e.g. `1 @ 2 @ 3`
- `Quaternion` for rotation
- `Matrix4x4` for transforms

#### Stepping

If you want to execute behavior for a subclass of `SRObject` on every frame, you can override its `step:` method.

The method is passed the amount of time in seconds since the last frame.

Objects will stop stepping if an error occurs within their `step:` method.

#### Rendering

You can override the `renderOn:` method of a subclass of `SRObject` to display .
This method will be called every frame and is passed an instance of SRRenderer, which provides graphical primitives for you to call.

Objects will stop rendering if an error occurs within their `renderOn:` method.

It is often not necessary to override `renderOn:`.
Consider if you can achieve the same thing by adding children to your object (e.g. `SRCube` for displaying a cube).

#### Physics

Add an `SRPhysicsBody` with at least one shape to give an object rigid body physics.
The body moves, and its other children, such as an `SRCube`, move with it.

```
body := SRPhysicsBody new
	addChild: (SRPhysicsShapeBox new size: 20cm @ 20cm @ 20cm);
	addChild: (SRCube new scale: 20cm @ 20cm @ 20cm);
	translation: 0 @ 2 @ -1;
	yourself.
world addChild: body.
```

- **Shapes**: `SRPhysicsShapeBox`, `SRPhysicsShapeSphere` and `SRPhysicsShapeCapsule`. Only direct children of a body count; a body can have several.
- **Motion types**: `beDynamic` (default) for bodies moved by physics, `beKinematic` for bodies that you move and that push others, `beStatic` for floors and walls.
- **Motion**: `linearVelocity:`, `angularVelocity:` and `applyImpulse:` affect dynamic bodies. Setting the transform of a dynamic or static body teleports it.
- **Timing**: changes are collected and sent to the physics simulation together at the end of a frame's stepping, or earlier if a query needs them.
- **Restarting**: bodies keep their velocities and contacts when the world is stopped and started again or the image is saved and reopened.
- **Collisions**: override `onCollisionStarted:` and `onCollisionEnded:` in a subclass of `SRPhysicsBody`.
- **Collision events**: dependents of a body or area receive `update:with:` with `#collisionStarted` or `#collisionEnded` and an `SRPhysicsCollisionEvent`. It answers the `object`, the `other` one and, when a contact starts, its `point` and `normal`.
- **Areas**: an `SRPhysicsArea` with shapes notices bodies without touching them. Override `onBodyEntered:` and `onBodyExited:`, or ask for `overlappingBodies`. Inside a body, it follows that body and ignores it. Its `collisionMask:` alone decides what it notices; add `SRPhysicsLayers static` or `SRPhysicsLayers area` to include static bodies or other areas. Fast bodies can pass through small areas unnoticed.
- **Filtering**: two bodies collide if the `collisionMask:` of each includes one of the `collisionLayers:` of the other. See `SRPhysicsLayers`. The lowest bit is reserved for static bodies, which collide with everything, and the highest for areas.
- **Queries**: `world physicsSimulation` answers `raycast:maxDistance:mask:` and `bodiesOverlapping:mask:`. They skip areas unless the mask includes them.
- **Scale**: spheres and capsules need the same scale on all axes, and rotated boxes cannot be inside a non-uniformly scaled body.

Bodies cannot be nested. Add an `SRPhysicsVisualizer` to the world to see all shapes, or an `SRPhysicsPlayground` for a demo.

#### Other

Simple graphical objects that you can use to quickly visualize something include:

- `SRCube`
- `SRSphere`

## Troubleshooting

### Launching the Squeak environment from the main screen fails with 'Fetching images failed!'

If you do not want to fetch an image on launch, disable the 'Fetch image from remote on launch' setting.

If you do want to fetch an image on launch, ensure that the endpoint is visible on the device.
You may have to reverse forward the port by running e.g. `adb reverse tcp:8080 tcp:8080` for port 8080.
The log pane on the launch screen shows the underlying error.

### The app will not launch from Android Studio at all

`Process 'command '../run-setup.sh'' finished with non-zero exit value 1'`

Make sure that only one Android device is available (check with `adb devices`).
Shut down any emulated devices in Android Studio.
Also make sure that adb is in your PATH.

### After launching the XR environment, the app is stuck in the loading screen

Take a look at the logcat output.

If it cannot find `SqueakV60.sources`, you need to click the 'Reset image' button once in the launch screen.

If it does not say 'Starting new XR world', make sure that there is no SRWorld running in the image you are trying to launch (`SRWorld allInstancesDo: #stop`).

### My subclass of SRObject is not properly initialized / errors when calling methods like addChild:

Make sure that the `initialize` method of your object calls `super initialize`; the earlier the better.

## Working with dependencies locally

You can work with local copies of some dependencies by setting the following variables to the respective paths in `dev.properties` in the repository root (`var=path`):

```
rlOpenXRRepo
opensmalltalkvmRepo
raylibRepo
```
