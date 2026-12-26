Class {
	#name : #SRWorld,
	#superclass : #SRObject,
	#instVars : [
		'cameraTransform',
		'cycleSemaphore',
		'firstPassRenderBuffer',
		'floorGeometry',
		'gizmoPainter',
		'haloState',
		'keyboardFocus',
		'lastFrameTime',
		'lightsBuffer',
		'needsSetup',
		'pendingFrameActions',
		'project',
		'ranStartScript',
		'running',
		'secondPassRenderBuffer',
		'secondStart',
		'shutDownWithoutQuitting',
		'steppedObjectsBuffer',
		'supportsHandTracking',
		'traversalStack',
		'visualEnvironment',
		'worldProcess',
		'rendererOrchestrator',
		'avatars',
		'physicsSimulation'
	],
	#classVars : [
		'Current',
		'ForcedScavenges',
		'FrameCount',
		'FrameStartEdenPercent',
		'HaloAnchorMode',
		'HaloDistance',
		'HaloSpecies',
		'HighlightStrength',
		'HolodeckFloor',
		'KeyDict',
		'LogFPS',
		'PendingFrameActions',
		'RenderFrame',
		'RunStartScriptInFlat',
		'RunStartScriptInXR',
		'ScavengeAtFrameStart',
		'StartMCPServer'
	],
	#category : #'SqueakXR-Objects'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:17'
}
SRWorld class >> canLeaveWhileRunning: anAvatarOrNil [

	^ anAvatarOrNil notNil and: [anAvatarOrNil renderer rendersViews]
]

{ #category : #'as yet unclassified' }
SRWorld class >> clearRenderFrame [

	RenderFrame := nil
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 1/16/2026 15:24'
}
SRWorld class >> createKeyDict [ 

	"A bug on ARMv8 Android causes a segfault if we create this dict in the keyDict method directly.
	A layer of indirection, like this method, fixes it."
	| keyDict |
	keyDict := {
		0 -> nil.
		39 -> $'.
		44 -> $,.
		45 -> $-.
		46 -> $..
		47 -> $/.
		48 -> $0.
		49 -> $1.
		50 -> $2.
		51 -> $3.
		52 -> $4.
		53 -> $5.
		54 -> $6.
		55 -> $7.
		56 -> $8.
		57 -> $9.
		59 -> $;.
		61 -> $=.
		65 -> $a.
		66 -> $b.
		67 -> $c.
		68 -> $d.
		69 -> $e.
		70 -> $f.
		71 -> $g.
		72 -> $h.
		73 -> $i.
		74 -> $j.
		75 -> $k.
		76 -> $l.
		77 -> $m.
		78 -> $n.
		79 -> $o.
		80 -> $p.
		81 -> $q.
		82 -> $r.
		83 -> $s.
		84 -> $t.
		85 -> $u.
		86 -> $v.
		87 -> $w.
		88 -> $x.
		89 -> $y.
		90 -> $z.
		91 -> $[.
		92 -> $\.
		93 -> $].
		96 -> $`.
		32 -> Character space.
		256 -> Character escape.
		257 -> Character return.
		258 -> Character tab.
		259 -> Character backspace.
		260 -> Character insert.
		261 -> Character delete.
		262 -> Character arrowRight.
		263 -> Character arrowLeft.
		264 -> Character arrowDown.
		265 -> Character arrowUp.
		266 -> Character pageUp.
		267 -> Character pageDown.
		268 -> Character home.
		269 -> Character end.
		280 -> nil "capsLock".
		281 -> nil "scroll_lock".
		282 -> nil "num_lock".
		283 -> nil "print_screen".
		284 -> nil "pause".
		290 -> nil "F1".
		291 -> nil "F2".
		292 -> nil "F3".
		293 -> nil "F4".
		294 -> nil "F5".
		295 -> nil "F6".
		296 -> nil "F7".
		297 -> nil "F8".
		298 -> nil "F9".
		299 -> nil "F10".
		300 -> nil "F11".
		301 -> nil "F12".
		340 -> nil "left_shift".
		341 -> nil "left_control".
		342 -> nil "left_alt".
		343 -> nil "left_super".
		344 -> nil "right_shift".
		345 -> nil "right_control".
		346 -> nil "right_alt".
		347 -> nil "right_super".
		348 -> nil "kb_menu".
		320 -> 0 "num0".
		321 -> 1 "num1".
		322 -> 2 "num2".
		323 -> 3 "num3".
		324 -> 4 "num4".
		325 -> 5 "num5".
		326 -> 6 "num6".
		327 -> 7 "num7".
		328 -> 8 "num8".
		329 -> 9 "num9".
		330 -> nil "numDec".
		331 -> $/ "numDiv".
		332 -> $* "numMul".
		333 -> $- "numSub".
		334 -> $+ "numAdd".
		335 -> Character return. 
	} as: Dictionary.

	keyDict addAll: ({
		0 -> nil.
		39 -> $".
		44 -> $<.
		45 -> $_.
		46 -> $>.
		47 -> $?.
		48 -> $).
		49 -> $!.
		50 -> $@.
		51 -> $#.
		52 -> $$.
		53 -> $%.
		54 -> $^.
		55 -> $&.
		56 -> $*.
		57 -> $(.
		59 -> $:.
		61 -> $+.
		65 -> $A.
		66 -> $B.
		67 -> $C.
		68 -> $D.
		69 -> $E.
		70 -> $F.
		71 -> $G.
		72 -> $H.
		73 -> $I.
		74 -> $J.
		75 -> $K.
		76 -> $L.
		77 -> $M.
		78 -> $N.
		79 -> $O.
		80 -> $P.
		81 -> $Q.
		82 -> $R.
		83 -> $S.
		84 -> $T.
		85 -> $U.
		86 -> $V.
		87 -> $W.
		88 -> $X.
		89 -> $Y.
		90 -> $Z.
		91 -> ${.
		92 -> $|.
		93 -> $}.
		96 -> $~.
		32 -> Character space.
		256 -> Character escape.
		257 -> Character return.
		258 -> Character tab.
		259 -> Character backspace.
		260 -> Character insert.
		261 -> Character delete.
		262 -> Character arrowRight.
		263 -> Character arrowLeft.
		264 -> Character arrowDown.
		265 -> Character arrowUp.
		266 -> Character pageUp.
		267 -> Character pageDown.
		268 -> Character home.
		269 -> Character end.
		280 -> nil "capsLock".
		281 -> nil "scroll_lock".
		282 -> nil "num_lock".
		283 -> nil "print_screen".
		284 -> nil "pause".
		290 -> nil "F1".
		291 -> nil "F2".
		292 -> nil "F3".
		293 -> nil "F4".
		294 -> nil "F5".
		295 -> nil "F6".
		296 -> nil "F7".
		297 -> nil "F8".
		298 -> nil "F9".
		299 -> nil "F10".
		300 -> nil "F11".
		301 -> nil "F12".
		340 -> nil "left_shift".
		341 -> nil "left_control".
		342 -> nil "left_alt".
		343 -> nil "left_super".
		344 -> nil "right_shift".
		345 -> nil "right_control".
		346 -> nil "right_alt".
		347 -> nil "right_super".
		348 -> nil "kb_menu".
		320 -> 0 "num0".
		321 -> 1 "num1".
		322 -> 2 "num2".
		323 -> 3 "num3".
		324 -> 4 "num4".
		325 -> 5 "num5".
		326 -> 6 "num6".
		327 -> 7 "num7".
		328 -> 8 "num8".
		329 -> 9 "num9".
		330 -> nil "numDec".
		331 -> $/ "numDiv".
		332 -> $* "numMul".
		333 -> $- "numSub".
		334 -> $+ "numAdd".
		335 -> Character return. 
	} collect: [:assoc | assoc key: assoc key + self shiftValueOffset]).
	
	^keyDict
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 4/2/2026 16:43'
}
SRWorld class >> current [

	^ Current
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 4/2/2026 16:46'
}
SRWorld class >> current: aSRWorld [

	Current := aSRWorld
]

{ #category : #'as yet unclassified' }
SRWorld class >> ensureRenderFrame: world deltaTime: deltaTime [

	^ RenderFrame
		ifNil: [
			RenderFrame := SRFrame
				world: world
				deltaTime: deltaTime]
		ifNotNil: [
			RenderFrame isOld: true]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/14/2026 16:46'
}
SRWorld class >> frameCount [
	"Frames completed since the image started; read by SWAProcessSampler."

	^ FrameCount ifNil: [0]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 11/4/2026 16:49'
}
SRWorld class >> haloAnchorMode [
	<preference: 'Halo Anchor Mode'
		category: 'SqueakXR'
		description: 'Where to anchor the Halo'
		type: #String>
	^ HaloAnchorMode ifNil: [SRHaloAnchor default]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 11/4/2026 16:49'
}
SRWorld class >> haloAnchorMode: anAnchorMode [
	HaloAnchorMode := anAnchorMode
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 10/29/2026 15:14'
}
SRWorld class >> haloDistance [
	<preference: 'Halo Distance (m)'
		category: 'SqueakXR'
		description: 'How far to place the Halo away from the user, if placing it in the world. Value in meters.'
		type: #Number>
	^ HaloDistance ifNil: [HaloDistance := 1]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 10/29/2026 15:14'
}
SRWorld class >> haloDistance: aNumber [
	HaloDistance := aNumber
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 10/29/2026 13:03'
}
SRWorld class >> haloSpecies [
	<preference: 'Halo Species'
		category: 'SqueakXR'
		description: 'Which class to use as Halo'
		type: #String>
	^ HaloSpecies ifNil: [SRButterflyHalo]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 10/29/2026 12:50'
}
SRWorld class >> haloSpecies: aClass [
	HaloSpecies := aClass
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 12/15/2026 16:16'
}
SRWorld class >> highlightStrength [
	<preference: 'Highlight Strength'
		category: 'SqueakXR'
		description: 'Alpha factor for highlight rendering, range 0-1 with 1 being full strength.'
		type: #Number>
	^ HighlightStrength ifNil: [HighlightStrength := 0.5]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 12/15/2026 16:16'
}
SRWorld class >> highlightStrength: aNumber [

	HighlightStrength := aNumber min: 1.0 max: 0.0
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 10:50'
}
SRWorld class >> holodeckFloor [
	<preference: 'Holodeck floor'
		category: 'SqueakXR'
		description: 'An unbounded floor at y = 0 that the empty world walks, teleports and aims onto, and continuous locomotion without an app.'
		type: #Boolean>
	^ HolodeckFloor ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 10:50'
}
SRWorld class >> holodeckFloor: aBoolean [

	HolodeckFloor := aBoolean
]

{
	#category : #'shader sources',
	#'squeak_changestamp' : 'phkeese-MCPServer 11/25/2026 14:07'
}
SRWorld class >> holodeckGrid [
	<shaderSource: #holodeckGrid>
	"Pristine grid (bgolus) on the platform quad, fading with distance. A rim marks the edge.
	grid = spacing, half the platform size, fade start, fade end; vertex positions are already in world space."
	^ {
		#uniforms -> #(gridColor floorColor grid).
		#vert -> '#version 450

layout(location = 0) in vec3 vertexPosition;

layout(location = 0) uniform mat4 mvp;

layout(location = 0) out vec3 fragPosition;
layout(location = 1) out vec3 eyePosition;

void main()
{
    vec4 eye = inverse(mvp) * vec4(0.0, 0.0, 1.0, 0.0);
    eyePosition = eye.xyz / eye.w;
    fragPosition = vertexPosition;
    gl_Position = mvp * vec4(vertexPosition, 1.0);
}
'.
		#frag -> '#version 450

#define LINE_WIDTH vec2(0.02)

layout(location = 0) in vec3 fragPosition;
layout(location = 1) in vec3 eyePosition;

layout(location = 1) uniform vec4 gridColor;
layout(location = 2) uniform vec4 floorColor;
layout(location = 3) uniform vec4 grid;

layout(location = 0) out vec4 finalColor;

float pristineGrid(vec2 uv, vec2 lineWidth)
{
    lineWidth = clamp(lineWidth, 0.0, 1.0);
    vec2 dx = dFdx(uv);
    vec2 dy = dFdy(uv);
    vec2 uvDeriv = vec2(length(vec2(dx.x, dy.x)), length(vec2(dx.y, dy.y)));
    bvec2 invertLine = greaterThan(lineWidth, vec2(0.5));
    vec2 targetWidth = mix(lineWidth, 1.0 - lineWidth, invertLine);
    vec2 drawWidth = min(max(targetWidth, uvDeriv), vec2(0.5));
    vec2 lineAA = max(uvDeriv, vec2(0.000001)) * 1.5;
    vec2 gridUV = abs(fract(uv) * 2.0 - 1.0);
    gridUV = mix(1.0 - gridUV, gridUV, invertLine);
    vec2 grid2 = smoothstep(drawWidth + lineAA, drawWidth - lineAA, gridUV);
    grid2 *= clamp(targetWidth / drawWidth, 0.0, 1.0);
    grid2 = mix(grid2, targetWidth, clamp(uvDeriv * 2.0 - 1.0, 0.0, 1.0));
    grid2 = mix(grid2, 1.0 - grid2, invertLine);
    return mix(grid2.x, 1.0, grid2.y);
}

void main()
{
    float line = pristineGrid(fragPosition.xz / grid.x, LINE_WIDTH);
    float far = smoothstep(grid.z, grid.w, length(fragPosition.xz - eyePosition.xz));

    vec2 toEdge = (grid.y - abs(fragPosition.xz)) / fwidth(fragPosition.xz);
    float edge = 1.0 - min(min(toEdge.x, toEdge.y) / 1.5, 1.0);

    float amount = max(line * (1.0 - far), edge);
    float alpha = mix(floorColor.a, 1.0, amount);
    if (alpha <= 0.0) discard;
    finalColor = vec4(mix(floorColor.rgb * floorColor.a, gridColor.rgb, amount) / alpha, alpha);
}
'
	} as: Dictionary
]

{ #category : #'as yet unclassified' }
SRWorld class >> initialize [

	" self initialize "
	
	Smalltalk
		addToStartUpList: self;
		addToShutDownList: self.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 2/16/2026 14:31'
}
SRWorld class >> keyDict [

	^ KeyDict ifNil: [
		KeyDict := self createKeyDict]
]

{ #category : #'as yet unclassified' }
SRWorld class >> keyFor: charCode shift: isShiftPressed [

	"see KeyboardKey in raylib.h"
	
	^ self keyDict at: (charCode + (isShiftPressed ifFalse: [0] ifTrue: [self shiftValueOffset]))
		ifAbsent: [nil]
	
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 7/30/2026 09:57'
}
SRWorld class >> logFPS [
	<preference: 'Log FPS'
		category: 'SqueakXR'
		description: 'Whether the render loop should periodically show the current FPS on the Transcript'
		type: #Boolean>
	^ LogFPS ifNil: [LogFPS := false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 7/30/2026 09:57'
}
SRWorld class >> logFPS: aBoolean [

	LogFPS := aBoolean
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 4/2/2026 16:43'
}
SRWorld class >> resetCurrent [

	Current := nil
]

{ #category : #'as yet unclassified' }
SRWorld class >> runStartScriptInFlat [
	<preference: 'Run Start Script in Flat'
		category: 'SqueakXR'
		description: 'Whether to run the start script in a flat (non-XR) environment'
		type: #Boolean>
	^ RunStartScriptInFlat ifNil: [RunStartScriptInFlat := true]
]

{ #category : #'as yet unclassified' }
SRWorld class >> runStartScriptInFlat: aBoolean [

	RunStartScriptInFlat := aBoolean
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 6/3/2026 10:02'
}
SRWorld class >> runStartScriptInXR [
	<preference: 'Run Start Script in XR'
		category: 'SqueakXR'
		description: 'Whether to run the start script in an XR environment'
		type: #Boolean>
	^ RunStartScriptInXR ifNil: [RunStartScriptInXR := true]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 6/3/2026 10:03'
}
SRWorld class >> runStartScriptInXR: aBoolean [

	RunStartScriptInXR := aBoolean
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 18:50'
}
SRWorld class >> saveAndQuit: aMenu [
	<xrMenu: #(world) label: 'Save and Quit' priority: 10001>

	self snapshotAndQuit: true
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 18:50'
}
SRWorld class >> saveImage: aMenu [
	<xrMenu: #(world) label: 'Save Image' priority: 10000>

	self snapshotAndQuit: false
]

{ #category : #'as yet unclassified' }
SRWorld class >> shiftValueOffset [

	^ 1000
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRWorld class >> shutDown: quitting [

	"Exiting with a live OpenXR session hangs Virtual Desktop's runtime."

	| worlds |
	worlds := self allInstances.
	worlds do: [:world | world shutDown: quitting; savePhysics].
	quitting ifTrue: [worlds do: [:world | world releaseRenderers]].
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 18:50'
}
SRWorld class >> snapshotAndQuit: aBoolean [
	"The world process is suspended during the startUp/shutDown procedure, so it must run in a separate process."

	[Smalltalk snapshot: true andQuit: aBoolean] fork
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 6/3/2026 10:23'
}
SRWorld class >> startMCPServer [
	<preference: 'Start MCP Server'
		category: 'SqueakXR'
		description: 'Whether the start script should start an SBMCPServer (if available)'
		type: #Boolean>
	^ StartMCPServer ifNil: [StartMCPServer := false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 6/3/2026 10:23'
}
SRWorld class >> startMCPServer: aBoolean [

	StartMCPServer := aBoolean
]

{
	#category : #'system startup',
	#'squeak_changestamp' : 'leo-MCPServer 11/23/2026 14:14'
}
SRWorld class >> startUp: resuming [

	| worlds |
	worlds := self allInstances.
	worlds do: [:world | world startUp: resuming].
	
	(worlds noneSatisfy: [:world | world isRunning]) ifTrue: [
		(Smalltalk arguments includes: '--xr') ifTrue: [
			TranscriptStream redirectToStdOut: true.
			Transcript showln: 'Starting new XR world'.
			SRWorld new startXR]].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/3/2026 12:14'
}
SRWorld class >> stopWorld: aMenu [
	<xrMenu: #(world debug) label: 'Stop World' priority: 10000000>
	
	"Since the world process is suspended during the startUp/shutDown procedure,
	we cannot perform said procedure in the world process. Instead, create a new process for it."
	| world |
	world := aMenu world.
	Project current addDeferredUIMessage: [world stopWorldAndLeaveProject].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:33'
}
SRWorld class >> xrMenuAddDesktopUser: aMenu [
	<xrMenu: #(world debug) label: 'Add Desktop User' priority: 9010>

	| world |
	world := aMenu world.
	world addDeferredFrameMessage: [world addDesktopUser].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRWorld class >> xrMenuAddHeadsetUser: aMenu [
	<xrMenu: #(world debug) label: 'Add Headset User (Shift+F11)' priority: 9015>
	| world |
	world := aMenu world.
	world addDeferredFrameMessage: [world addHeadsetUser].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:17'
}
SRWorld class >> xrMenuRemoveDesktopUser: aMenu [
	<xrMenu: #(world debug) label: 'Remove Desktop User' priority: 9020>

	| world |
	world := aMenu world.
	world addDeferredFrameMessage: [world removeDesktopUser].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:17'
}
SRWorld class >> xrMenuRemoveHeadsetUser: aMenu [
	<xrMenu: #(world debug) label: 'Remove Headset User' priority: 9025>

	| world |
	world := aMenu world.
	world addDeferredFrameMessage: [world removeHeadsetUser].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRWorld >> actingAvatar [

	^ SRActingAvatarVariable value ifNil: [
		SRClickingHandVariable value ifNotNil: [:hand | hand avatar]]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/15/2026 13:46'
}
SRWorld >> actingOrFirstAvatar [

	^ self actingAvatar ifNil: [self avatars first]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:53'
}
SRWorld >> addAvatar: anAvatar [

	(self avatarList identityIncludes: anAvatar) ifFalse: [self avatarList add: anAvatar].
]

{
	#category : #'between-frame actions',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> addDeferredFrameMessage: aBlock [

	self isRunning ifFalse: [^ self].
	self pendingFrameActions add: aBlock.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo 11/25/2026 18:02'
}
SRWorld >> addDesktopUser [


	^ self addChild: SRAvatar desktop
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRWorld >> addHeadsetUser [
	"Only one avatar can render to the headset, see SRRendererOrchestrator>>assertRenderable."
	(self avatars anySatisfy: [:each | each renderer isXR]) ifTrue: [^ nil].
	^ self addChild: SRAvatar xr
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 11/25/2026 16:07'
}
SRWorld >> addHighlight: color [
	
	self collisionGeometryDo: [:geom |
		geom drawGizmoOn: self gizmoPainter colored: color ].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer (jl) 10/20/2026 18:45'
}
SRWorld >> adjustPreferences [

	self log.
	"Debug axes are installed per world, so a world started after the preference was
	set would otherwise come up without them while the preference reads true."
	self updateDebugAxes.
	self isXR ifTrue: [
		"Display relativeUiScaleFactor: 1.0."
		UIManager openToolsAttachedToMouseCursor: false.
		"Disable the drop shadow, ensures that the size of a Morph texture is not affected by focus"
		Preferences disable: #menuAppearance3d].
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:25'
}
SRWorld >> assertWorldIsNotRunning [

	self class current ifNotNil: [self error: 'A world is already running!']
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:53'
}
SRWorld >> avatarList [
	"Kept up to date by SRAvatar>>onWorldChanged:. A world from before that is scanned once."

	^ avatars ifNil: [avatars := (self allDescendants select: [:each | each isAvatar]) asOrderedCollection]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:53'
}
SRWorld >> avatars [

	^ self avatarList copy
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:53'
}
SRWorld >> avatarsDo: aBlock [
	"Without the copy #avatars makes, for code that runs every frame."

	self avatarList do: aBlock.
]

{
	#category : #cache,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:36'
}
SRWorld >> cacheAt: aKey ifAbsentPut: aBlock [
	"The cache is shared by all renderers, see SRRendererOrchestrator."

	^ self rendererOrchestrator cacheAt: aKey ifAbsentPut: aBlock
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/14/2026 16:16'
}
SRWorld >> camera [
	"TODO: add a render time hook for fetching the correct transform."

	^ self actingOrFirstAvatar camera
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/18/2026 17:01'
}
SRWorld >> cancelInterruptedFrame [

	worldProcess isTerminated ifFalse: [worldProcess signalException: CancelFrame new]
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:27'
}
SRWorld >> collisionGeometry [
	"The floor turns the world itself into a collision target, hence the preference."

	| size |
	self hasHolodeckFloor ifFalse: [^ nil].
	size := self holodeckSize.
	(floorGeometry notNil and: [floorGeometry width = size]) ifTrue: [^ floorGeometry].
	^ floorGeometry := (SRCollisionPlane
		point: Vector3 zero
		normal: Vector3 up
		up: Vector3 forward
		width: size
		height: size)
			object: self;
			yourself
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:47'
}
SRWorld >> completeFrame [
	"Not per view: the first avatar's view would leave none for the others."

	[self rendererOrchestrator endFrame] ensure: [gizmoPainter clear].
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 15:15'
}
SRWorld >> confirmUsingExistingAvatars [

	^ self confirm: 'This world is already set up with an avatar. Proceed without setting up a new one?'
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/20/2026 18:10'
}
SRWorld >> debugAxesLength [

	^ 10m
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:46'
}
SRWorld >> debugAxesTargets [

	| targets |
	targets := OrderedCollection with: self.
	targets addAll: self avatars.
	^ targets
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 16:06'
}
SRWorld >> debugHUD [

	^ self allDescendantsDetect: [:obj | obj isDebugHUD] ifNone: [nil]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRWorld >> defaultAvatar [

	^ self avatars first
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 12/14/2026 16:46'
}
SRWorld >> doOneCycle [

	| deltaTime startTime frame secondCurrent secondDelta |
	"First, before anything of this frame is built: whatever the previous frame
	allocated is dead by now, so a scavenge here keeps fewer survivors."
	SRFrameScavenger scavengeIfEdenFull.
	self runPendingBetweenFrameActions.
	startTime := DateAndTime now.
	deltaTime := ((startTime - lastFrameTime) asNanoSeconds / 1e9) asFloat.
	lastFrameTime := startTime.
	FrameCount := (FrameCount ifNil: [0]) + 1.
	
	self class logFPS ifTrue: [
		secondStart ifNil: [secondStart := DateAndTime now].
		secondCurrent := DateAndTime now.
		secondDelta := (secondCurrent - secondStart).
		secondDelta > 10 seconds ifTrue: [
			secondStart := DateAndTime now.
			Transcript showln: '=------ FPS: ', Raylib getFPS asString]].
	
	frame := self class ensureRenderFrame: self deltaTime: deltaTime.
	frame process.
	self class clearRenderFrame.
]

{
	#category : #xr,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRWorld >> enableHandTracking [

	self avatarsDo: [:each |
		each isControllerDriven ifTrue: [each enableHandTracking]].
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:53'
}
SRWorld >> ensureAvatar: anAvatar [
	"Answers whether starting should go on."

	self avatars ifNotEmpty: [^ self confirmUsingExistingAvatars].
	self addChild: anAvatar.
	^ true
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRWorld >> enterMorphicProject [

	| stopButton |
	self log.
	project := SRMorphicProject new.
	Project current addDeferredUIMessage: [
		project
			enter: false
			revert: false
			saveForRevert: false].
	project waitForStart.
	self morphicProjectEntered.
	
	stopButton := (SimpleButtonMorph newWithLabel: 'Stop')
		target: self;
		actionSelector: #stopWorldAndLeaveProject.
	project world addMorph: stopButton.
	stopButton position: 100 @ 100.
]

{
	#category : #'frame buffers',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> firstPassRenderBuffer [

	^ firstPassRenderBuffer ifNil: [firstPassRenderBuffer := OrderedCollection new: 256]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 11/11/2025 13:15'
}
SRWorld >> gizmoPainter [

	^ gizmoPainter
]

{
	#category : #interaction,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> grabTarget [

	^ nil
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/5/2026 18:07'
}
SRWorld >> haloSpec [ 

	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/24/2026 13:08'
}
SRWorld >> haloState [ 

	^ haloState
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:36'
}
SRWorld >> handleKeyPress: charCode [

	| isShiftDown |
	self keyboardFocus ifNil: [^ self].
	isShiftDown := SRDesktopInputState current isShiftDown.
	self keyboardFocus keyboardEvent: ((self class keyFor: charCode shift: isShiftDown)
		ifNil: [^ self])
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 10:50'
}
SRWorld >> hasHolodeckFloor [

	^ self class holodeckFloor
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 16:22'
}
SRWorld >> hasRunStartScript [

	^ ranStartScript == true
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 11:03'
}
SRWorld >> holodeckSize [

	^ SRRenderer gridSlices * SRRenderer gridSpacing
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 10/21/2026 14:57'
}
SRWorld >> initXrHandTracking [

	<cdecl: bool 'initXrHandTracking' () module: 'squeakxrnative'>
	^ self externalCallFailed
]

{ #category : #'as yet unclassified' }
SRWorld >> initXrInput [

	<cdecl: SRXrInput* 'initXrInput' () module: 'squeakxrnative'>
	^ self externalCallFailed
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'jl 12/15/2026 13:54'
}
SRWorld >> initialize [

	super initialize.
	avatars := OrderedCollection new.
	
	running := false.
	needsSetup := false.
	ranStartScript := false.
	
	gizmoPainter := SRGizmoPainter new.
	self addChild: gizmoPainter.
	haloState := SRHaloState new.
	self addChild: haloState.
	
	cameraTransform := RlTransform new.
	visualEnvironment := SRVisualEnvironment new.
	
	shutDownWithoutQuitting := false.
	

	
]

{ #category : #startup }
SRWorld >> initializeWorldProcess [
	
	self log.
	self isXR ifTrue: [self startXrInput].
	Smalltalk at: #XRWorld put: self.
	self physicsSimulation start.
	self allDo: #onWorldStarted.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:23'
}
SRWorld >> invalidateCache [

	self rendererOrchestrator clearCache.
	self cacheInvalidated.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:26'
}
SRWorld >> isCursorTarget [
	"The holodeck floor stays solid but lets the pointing ray through."

	^ false
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 13:15'
}
SRWorld >> isProcessAlive [
	^ worldProcess notNil and: [worldProcess isTerminated not]
]

{ #category : #accessing }
SRWorld >> isRunning [

	^ running
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 5/11/2026 17:40'
}
SRWorld >> isRunning: aBoolean [

	running := aBoolean.
	running ifTrue: [self class current: self]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/3/2026 18:31'
}
SRWorld >> isSolid [
	^ true
]

{
	#category : #input,
	#'squeak_changestamp' : 'MCPServer (jl) 11/13/2026 15:13'
}
SRWorld >> isTyping [

	^ keyboardFocus notNil
]

{ #category : #'as yet unclassified' }
SRWorld >> isWorldObject [

	^ true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 16:59'
}
SRWorld >> isXR [

	^ self rendererOrchestrator hasXRRenderer
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRWorld >> isXrHandInteractionAvailable [

	<cdecl: bool 'isXrHandInteractionAvailable' () module: 'squeakxrnative'>
	^ self externalCallFailed
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRWorld >> isXrHandTrackingAimAvailable [

	<cdecl: bool 'isXrHandTrackingAimAvailable' () module: 'squeakxrnative'>
	^ self externalCallFailed
]

{ #category : #accessing }
SRWorld >> keyboardFocus [

	^ keyboardFocus
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 16:25'
}
SRWorld >> keyboardFocus: aSRObject [

	keyboardFocus := aSRObject
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 10/30/2026 17:04'
}
SRWorld >> lightsBuffer [

	^ lightsBuffer ifNil: [lightsBuffer := OrderedCollection new: SRLight maxCount]
]

{ #category : #'as yet unclassified' }
SRWorld >> log [

	self log: String empty
]

{ #category : #'as yet unclassified' }
SRWorld >> log: aString [

	FileStream stdout
		nextPut: Character cr;
		nextPutAll: 'Log: ';
		nextPutAll: thisContext sender sender asString.
	aString ifNotEmpty: [
		FileStream stdout nextPutAll: ' - ';
		nextPutAll: aString].
	FileStream stdout flush.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/7/2026 00:22'
}
SRWorld >> loop [

	["| profiling |
	
	profiling := true.
	[10 seconds wait. profiling := false] fork.
	MessageTally spyOn:
	[[profiling] whileTrue: [
		self doOneCycle. Processor yield]].
	Transcript showln: '================= PROFILING COMPLETE'."
	
	cycleSemaphore := Semaphore forMutualExclusion.
	
	[self isRunning] whileTrue: [
		cycleSemaphore critical: [
			[self doOneCycle]
				on: CancelFrame
				do: []]]
	]
		on: Error
		do: [:error |
			error printVerboseOn: Transcript.
			error pass].
	self class resetCurrent.
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer 6/8/2026 15:07'
}
SRWorld >> maybeStartMCPServer [

	| serverClass server |
	self class startMCPServer ifFalse: [^ self].
	serverClass := Smalltalk at: #SBMCPServer ifAbsent: [
		self log: 'SBMCPServer not available, skipping'.
		^ self].
	[server := serverClass current.
	server isRunning ifFalse: [server start].
	self log: 'MCP server started (singleton)'.
	server]
		on: Error
		do: [:e |
			self log: 'MCP server failed to start: ', e messageText.
			nil]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRWorld >> morphicProjectEntered [

	self allDo: #onMorphicWorldEntered
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 8/11/2026 16:23'
}
SRWorld >> morphicWorld [
	^ project ifNotNil: [:each | each world]
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer (leo) 10/28/2026 17:50'
}
SRWorld >> newWorldProcess: aBlock [

	^ aBlock newProcess
		name: 'XR World Process';
		priority: Processor userSchedulingPriority
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 8/3/2026 11:31'
}
SRWorld >> notifyObjectAdded: aSRObject [

	self changed: #descendantAdded with: aSRObject
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:46'
}
SRWorld >> notifyObjectRemoved: aSRObject oldParent: oldParent [

	self avatarsDo: [:each | each forget: aSRObject].
	self changed: #descendantRemoved with: {aSRObject. oldParent}.
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 11:36'
}
SRWorld >> onCacheInvalidated [
	"The holodeck grid shader is reached through the renderer, not a material, so nothing else resets it."

	(SRShader instances at: #holodeckGrid ifAbsent: [nil])
		ifNotNil: [:shader | shader onCacheInvalidated].
]

{
	#category : #'between-frame actions',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> pendingFrameActions [

	^ pendingFrameActions ifNil: [pendingFrameActions := OrderedCollection new]
]

{ #category : #accessing }
SRWorld >> physicsSimulation [

	^ physicsSimulation ifNil: [physicsSimulation := SRPhysicsSimulation new]
]

{ #category : #'as yet unclassified' }
SRWorld >> pollActions [

	<cdecl: SRXrActionStates 'pollActions' () module: 'squeakxrnative'>
	^ self externalCallFailed
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/26/2026 17:58'
}
SRWorld >> pollHandJoints [

	<cdecl: SRXrHandJoints 'pollHandJoints' () module: 'squeakxrnative'>
	^ self externalCallFailed
]

{
	#category : #'render-loop',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:17'
}
SRWorld >> prepareFrame [

	self rendererOrchestrator
		processPendingChanges;
		pollEvents.
	self isXR ifTrue: [self updateCameraTransform].
	self rendererOrchestrator beginFrame.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:36'
}
SRWorld >> processKeyInput [
	"The queue was drained in #completeFrame, before the raylib poll could discard it."

	SRDesktopInputState current pressedKeyCodes do: [:each |
		self handleKeyPress: each].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:31'
}
SRWorld >> project: aProject [

	project := aProject
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/11/2026 15:51'
}
SRWorld >> releaseRenderers [

	self isRunning ifTrue: [self rendererOrchestrator releaseRenderers].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:53'
}
SRWorld >> removeAvatar: anAvatar [

	self avatarList remove: anAvatar ifAbsent: [].
]

{
	#category : #cache,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:36'
}
SRWorld >> removeCacheAt: aKey [

	self rendererOrchestrator removeCacheAt: aKey.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:17'
}
SRWorld >> removeDesktopUser [

	^ self removeUserSuchThat: [:each | each renderer isXR not]
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:17'
}
SRWorld >> removeHeadsetUser [

	^ self removeUserSuchThat: [:each | each renderer isXR]
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:17'
}
SRWorld >> removeUserSuchThat: aBlock [
	"Answers the avatar that left, or nil. The last avatar with a view stays, the world would have nothing left to render to."

	| viewing leaving |
	viewing := self avatars select: [:each | self class canLeaveWhileRunning: each].
	viewing size > 1 ifFalse: [^ nil].
	leaving := viewing detect: aBlock ifNone: [^ nil].
	leaving remove.
	^ leaving
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/25/2026 16:20'
}
SRWorld >> renderMiniOn: aRenderer [

	"Rendering the holodeck here has shading issues and is way too big when holding it in our hand."
	aRenderer renderGridSlices: 10 spacing: 1
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:11'
}
SRWorld >> renderOn: aRenderer [
	"The slab sits just below the grid quad, or the two z-fight."

	self hasHolodeckFloor ifFalse: [^ aRenderer renderGridSlices: 10 spacing: 1].
	SRRenderer floorBackground ifTrue: [
		aRenderer renderSlabAt: 0 @ -1cm @ 0 size: self holodeckSize thickness: 50cm].
	aRenderer renderHolodeckGridSize: self holodeckSize
]

{
	#category : #'render-loop',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 16:59'
}
SRWorld >> rendererOrchestrator [

	^ rendererOrchestrator ifNil: [rendererOrchestrator := SRRendererOrchestrator for: self]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:05'
}
SRWorld >> resume [
	
	self log: self isRunning asString.
	(worldProcess notNil and: [self isRunning]) ifTrue: [
		needsSetup ifTrue: [
			needsSetup := false.
			self rendererOrchestrator setUp.
			self initializeWorldProcess.
			shutDownWithoutQuitting ifTrue: [
				"Process>>signalException: also resumes the process,
				so XR must already be set up."
				^ self cancelInterruptedFrame]].
		worldProcess resume].
]

{ #category : #running }
SRWorld >> runLoop [

	self loop.
	self physicsSimulation stop.
	self rendererOrchestrator shutDown
]

{
	#category : #'between-frame actions',
	#'squeak_changestamp' : 'MCPServer 10/12/2026 17:44'
}
SRWorld >> runPendingBetweenFrameActions [
	| due |
	(pendingFrameActions isNil or: [pendingFrameActions isEmpty]) ifTrue: [^ self].
	due := pendingFrameActions.
	pendingFrameActions := nil.
	due do: [:each |
		each ifNotNil: [
			[each value]
				on: Error
				do: [:e | self log: 'between-frame action failed: ', e description]]].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/22/2026 10:18'
}
SRWorld >> runStartScript [

	self log.

	"Ensure author initials are not empty to avoid dialog in XR.
	TODO: Users should be able to set this in XR"
	[Utilities authorInitials]
		on: ProvideAnswerNotification
		do: [:n | (n description includesSubstring: 'Please type your initials:') ifTrue: [
				Utilities setAuthorInitials: 'SqueakXR']].

	(self isXR not and: [self class runStartScriptInFlat not]) ifTrue: [^ self].

	"self maybeStartMCPServer."

	(self isXR and: [self class runStartScriptInXR not]) ifTrue: [^ self].
	"self log: 'trying yaros...'."
	"methodMorser := MethodMorser new.
	methodMorserMorph := methodMorser open.
	methodMorser
		addSpace: (MorseCodeSpace forEnvironment: self environment);
		server: (MorseYarosServer forYaros:
			(YarosServer new
				connector: (YarosWebSocketClientConnector remoteName: 'localhost' port: 8082);
				yourself));
		startConnection.
	1 second wait.
	methodMorser
		addProjects: (methodMorser spaces first projectsWithAllNames: {#SqueakXR});
		startAutoSync."
	"yaros2 := YarosServer new
		""connector: (YarosHTTPClientAndServerConnector remoteName: 'localhost' clientPort: 8083 serverPort: 8082);""
		connector: (YarosWebSocketClientConnector remoteName: 'localhost' port: 8082)
		yourself.
	yaros2 startServer.
	yaros2 startClient.
	Smalltalk at: #TheYaros put: yaros2.
	self log: 'yaros connected'."
	
	"[10 seconds wait. Project current world imageForm writePNGfileNamed: 'world-', DateAndTime now asUnixTime asString, '.png'.
	Transcript showln: '----------------- WROTE IMAGE'] fork."
	
	SRSceneTreeInspector openOn: self.
	
	self log: 'proceeding';
		"addChild: (SRMorphPanel new
			morph: methodMorserMorph;
			translation: -1 @ 1 @ -2.5);"
		addChild: (SRMorphPanel transcript
			translation: 1 @ 2 @ -2.5;
			rotation: (Quaternion angle: 180 axis: Vector3 up));
		addChild: (SRMorphPanel systemBrowser
			translation: 0 @ 1 @ -1.5;
			rotation: (Quaternion angle: 180 axis: Vector3 up));
		"addChild: (SRMorphPanel new
			morph: SystemBrowser default open dependents first;
			translation: 0 @ 2 @ -1.5);"
		addChild: (SRMorphPanel workspace
			translation: 1.5 @ 1 @ -1.5;
			rotation: (Quaternion angle: 180 axis: Vector3 up))";
		addChild: (SRMorphPanel new
			morph: SRSaveMorph new openInWorld;
			translation: -1.25 @ 1 @ -1.5)".
	
	"self addChild: (SRFrameTimeGraph new translation: 1 @ 1 @ -1)."
	
	"self addChild: (SRMorphPanel new morph: ((SimpleButtonMorph new
		label: 'Profile'
		font: (StrikeFont familyName: #DefaultTextStyle size: 20))
		extent: 200 @ 100;
		target: [[MessageTally spyOnProcess: self worldProcess forMilliseconds: 5000] fork];
		actionSelector: #value))."

	"self addChild: (SRInputDebugger new
		translation: 0@3@(-1)
	).
	
	self addChild: (SRSpinningCube new
		translation: 0@ 0.5 @0).
		
	self addChild: (SRCubeTower new
		translation: (1@1@0)
		""rotation: (Quaternion angle: 90 axis: Vector3 one normalized) ""
	).
	
	self addChild: (SRHaloConfigMenu new
		position: -2@1@ -2)."

	"self addChild: SRHaloPlayground new."

	"{Color red. Color green. Color blue} withIndexDo: [:col :i |
	self addChild: (SRMorphPanel new
		morph: (Morph new
			extent: 50 asPoint;
			color: col);
		translation: i * 0.2 + 9 @ 9.5 @ 9.5)]"
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 16:22'
}
SRWorld >> runStartScriptOnce [

	self hasRunStartScript ifTrue: [^ self].
	ranStartScript := true.
	self runStartScript
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRWorld >> savePhysics [

	physicsSimulation ifNotNil: [physicsSimulation saveVelocities].
]

{
	#category : #'frame buffers',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> secondPassRenderBuffer [

	^ secondPassRenderBuffer ifNil: [secondPassRenderBuffer := OrderedCollection new: 256]
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:25'
}
SRWorld >> setUpAvatar: anAvatar [

	self assertWorldIsNotRunning.
	^ self ensureAvatar: anAvatar
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/6/2026 23:42'
}
SRWorld >> shutDown: quitting [

	shutDownWithoutQuitting := quitting not.

	(self worldProcess notNil and: [self worldProcess isSuspended]) ifTrue: [^ self].

	cycleSemaphore
		ifNotNil: [
			"We need to wait for the world to finish the current loop"
			cycleSemaphore critical: [self suspend]]
		ifNil: [
			self suspend]
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer (leo) 10/28/2026 18:03'
}
SRWorld >> spawnNewWorldProcess [

	self worldProcess: (self newWorldProcess: [self runLoop]).
	self worldProcess resume
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:25'
}
SRWorld >> start [

	self assertWorldIsNotRunning.
	
	self log.
	self rendererOrchestrator assertRenderable.
	self worldProcess: (self newWorldProcess: [
		self rendererOrchestrator setUp.
		SRMenuRegistry current updateRegistry.
		self adjustPreferences;
			initializeWorldProcess;
			enterMorphicProject;
			runStartScriptOnce.
		lastFrameTime := DateAndTime now.
		self log: 'starting process'.
		self runLoop]).
	
	needsSetup := false.
	self isRunning: true.
	self resume.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:28'
}
SRWorld >> startFlat [

	(self setUpAvatar: SRAvatar desktop) ifTrue: [self start].
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:28'
}
SRWorld >> startFullscreen [

	| avatar |
	avatar := SRAvatar desktop.
	avatar renderer fullscreen: true.
	(self setUpAvatar: avatar) ifTrue: [self start].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRWorld >> startUp: resuming [

	self log.
	resuming ifTrue: [
		self invalidateCache.
		physicsSimulation ifNotNil: [physicsSimulation processRestarted].
		needsSetup := self isRunning].
	self resume
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:53'
}
SRWorld >> startXR [
	"rlOpenXRSetup binds the GL context InitWindow creates, so the renderer must be in place before #start."

	(self setUpAvatar: SRAvatar xr) ifTrue: [self start].
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:25'
}
SRWorld >> startXRWithDesktopUser [

	self assertWorldIsNotRunning.
	self avatars ifNotEmpty: [
		self confirmUsingExistingAvatars ifTrue: [self start].
		^ self].
	self addChild: SRAvatar xr.
	self addDesktopUser.
	self start.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRWorld >> startXrInput [
	self log: 'initXrInput'.
	self initXrInput.
	self log: 'initXrHandTracking'.
	supportsHandTracking := SRAvatar handTracking and: [self initXrHandTracking].
	supportsHandTracking ifTrue: [self enableHandTracking].
	Transcript showln: 'Handtracking: ', supportsHandTracking asString.
]

{
	#category : #'frame buffers',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> steppedObjectsBuffer [

	^ steppedObjectsBuffer ifNil: [steppedObjectsBuffer := OrderedCollection new: 256]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/9/2026 15:00'
}
SRWorld >> stop [

	"TODO: we should probably do this between frames"
	self invalidateCache;
		isRunning: false;
		allDo: #onWorldStopped.
	pendingFrameActions := nil.
	(Smalltalk at: #XRWorld ifAbsent: [nil]) ifNotNil: [:world |
		self == world ifTrue: [
			Smalltalk globals removeKey: #XRWorld
		]
	]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer (jl) 10/26/2026 15:57'
}
SRWorld >> stopAndWait [

	self stop.
	[self class current] whileNotNil: [Processor yield].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/2/2026 15:09'
}
SRWorld >> stopWorldAndLeaveProject [

	self stopAndWait.
	[project close]
		valueSupplyingAnswers: #(#('Do you really want to delete*' true)).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo 11/18/2026 15:04'
}
SRWorld >> supportsHandTracking [

	^ supportsHandTracking ifNil: [false]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 4/2/2026 16:53'
}
SRWorld >> suspend [

	worldProcess ifNotNil: [worldProcess suspend].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:36'
}
SRWorld >> updateActions: deltaTime [

	self isXR ifTrue: [
		self changed: #actionsUpdated with: self pollActions.
		self supportsHandTracking ifTrue: [
			self changed: #handJointsUpdated with: self pollHandJoints]].
	self changed: #desktopInputUpdated with: deltaTime.
	self processKeyInput.
]

{
	#category : #'render-loop',
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:36'
}
SRWorld >> updateCameraTransform [

	Raylib rlOpenXRUpdateCameraTransform: cameraTransform.
	self changed: #cameraTransformUpdated with: cameraTransform.
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/20/2026 18:04'
}
SRWorld >> updateDebugAxes [

	| show |
	show := SRAxes showAxes.
	self debugAxesTargets do: [:each | each showAxes: show].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 10/30/2026 17:04'
}
SRWorld >> visualEnvironment [

	^ visualEnvironment
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 10/30/2026 17:04'
}
SRWorld >> visualEnvironment: aVisualEnvironment [

	visualEnvironment := aVisualEnvironment.
]

{
	#category : #cache,
	#'squeak_changestamp' : 'jl-MCPServer 12/15/2026 13:46'
}
SRWorld >> wantsHalo [

	^ false
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRWorld >> withAllObjectsDo: aBlock [

	| stack |
	stack := traversalStack.
	traversalStack := nil.
	stack ifNil: [stack := OrderedCollection new: 256].
	self withAllObjectsDo: aBlock usingStack: stack.
	traversalStack := stack.
]

{ #category : #accessing }
SRWorld >> worldProcess [

	^ worldProcess
]

{ #category : #accessing }
SRWorld >> worldProcess: aProcess [

	worldProcess := aProcess
]
