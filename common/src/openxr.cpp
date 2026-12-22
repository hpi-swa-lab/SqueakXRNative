#include <rlOpenXR.h>
#include <string>
#include <vector>
#include <iostream>
#include <array>
#include <algorithm>
#include <cstring>

XrPath createXrPath(const char *pathString) {
    XrPath xrPath;
    if (XR_FAILED(xrStringToPath(rlGetXRInstance(), pathString, &xrPath))) {
        std::cerr << "Failed to get xrPath for " << pathString << "\n";
    }
    return xrPath;
}

bool isInstanceExtensionOffered(const char *name) {
    uint32_t count = 0;
    if (XR_FAILED(xrEnumerateInstanceExtensionProperties(nullptr, 0, &count, nullptr))) return false;
    std::vector<XrExtensionProperties> properties(count, {XR_TYPE_EXTENSION_PROPERTIES});
    if (XR_FAILED(xrEnumerateInstanceExtensionProperties(nullptr, count, &count, properties.data()))) return false;
    return std::any_of(properties.begin(), properties.end(), [&](const XrExtensionProperties &each) {
        return strcmp(each.extensionName, name) == 0;
    });
}

std::string fromXrPath(XrPath path) {
    uint32_t length;
    char content[XR_MAX_PATH_LENGTH];
    std::string str;
    if (XR_SUCCEEDED(xrPathToString(rlGetXRInstance(), path, XR_MAX_PATH_LENGTH, &length, content))) {
        str = content;
    } else {
        std::cerr << "Failed to retrieve string for XrPath";
    }
    return str;
}

struct SqueakXrInput {
    XrActionSet actionSet;
    XrAction aimPoseAction;
    XrAction triggerAction;
    XrAction squeezeAction;
    XrAction aPressAction;
    XrAction bPressAction;
    XrAction xPressAction;
    XrAction yPressAction;
    XrAction menuPressAction;
    XrAction thumbstickXAction;
    XrAction thumbstickYAction;
    XrAction handAimPoseAction;
    XrAction handGripPoseAction;
    XrAction handPinchPoseAction;
    XrAction handPokePoseAction;
    XrAction handPinchValueAction;
    XrAction handPinchReadyAction;
    XrAction handGraspValueAction;
    XrAction handGraspReadyAction;
    XrAction handAimActivateValueAction;
    XrAction handAimActivateReadyAction;
    std::array<XrPath, 2> handPaths;
    std::array<XrSpace, 2> aimPoseSpaces;
    std::array<XrSpace, 2> handAimPoseSpaces;
    std::array<XrSpace, 2> handGripPoseSpaces;
    std::array<XrSpace, 2> handPinchPoseSpaces;
    std::array<XrSpace, 2> handPokePoseSpaces;
    std::array<XrActionStateFloat, 2> triggerState;
    std::array<XrActionStateFloat, 2> squeezeState;
    XrActionStateBoolean aPressState;
    XrActionStateBoolean bPressState;
    XrActionStateBoolean xPressState;
    XrActionStateBoolean yPressState;
    XrActionStateBoolean menuPressState;
    std::array<XrActionStateFloat, 2> thumbstickXState;
    std::array<XrActionStateFloat, 2> thumbstickYState;
};

SqueakXrInput xrInput {};
bool xrInputReady = false;
bool handInteractionAvailable = false;
bool handTrackingAimAvailable = false;

extern "C" void releaseXrInput();

// Adapted from https://openxr-tutorial.com/android/opengles/4-actions.html#interactions
extern "C" SqueakXrInput* initXrInput() {
    std::cout << "Initializing XR input\n";
    // Handles from a previous session died with its XrInstance; never reuse them.
    releaseXrInput();
    auto xrInstance = rlGetXRInstance();
    auto xrSession = rlGetXRSession();

    // Create ActionSet

    XrActionSetCreateInfo actionSetCreateInfo {XR_TYPE_ACTION_SET_CREATE_INFO};
    strncpy(actionSetCreateInfo.actionSetName, "squeakxr-actionset", XR_MAX_ACTION_SET_NAME_SIZE);
    strncpy(actionSetCreateInfo.localizedActionSetName, "SqueakXR ActionSet", XR_MAX_LOCALIZED_ACTION_SET_NAME_SIZE);
    actionSetCreateInfo.priority = 0;

    if (XR_FAILED(xrCreateActionSet(xrInstance, &actionSetCreateInfo, &xrInput.actionSet))) {
        std::cerr << "Failed to create ActionSet\n";
        return nullptr;
    }

    // Output structs must carry their type, strict runtimes (e.g. Virtual Desktop) validate it
    xrInput.triggerState.fill({XR_TYPE_ACTION_STATE_FLOAT});
    xrInput.squeezeState.fill({XR_TYPE_ACTION_STATE_FLOAT});
    xrInput.thumbstickXState.fill({XR_TYPE_ACTION_STATE_FLOAT});
    xrInput.thumbstickYState.fill({XR_TYPE_ACTION_STATE_FLOAT});
    xrInput.aPressState = {XR_TYPE_ACTION_STATE_BOOLEAN};
    xrInput.bPressState = {XR_TYPE_ACTION_STATE_BOOLEAN};
    xrInput.xPressState = {XR_TYPE_ACTION_STATE_BOOLEAN};
    xrInput.yPressState = {XR_TYPE_ACTION_STATE_BOOLEAN};
    xrInput.menuPressState = {XR_TYPE_ACTION_STATE_BOOLEAN};

    // Create Actions
    xrInput.handPaths = {createXrPath("/user/hand/left"), createXrPath("/user/hand/right")};
    #define LEFT_HAND_PATH xrInput.handPaths[0]
    #define RIGHT_HAND_PATH xrInput.handPaths[1]
    bool createActionsSuccessful = true;
    auto createAction = [&](XrAction &xrAction, const char* name, XrActionType actionType, std::vector<XrPath> subactionPaths) -> void {
        XrActionCreateInfo actionCreateInfo {XR_TYPE_ACTION_CREATE_INFO};
        strncpy(actionCreateInfo.actionName, name, XR_MAX_ACTION_NAME_SIZE);
        strncpy(actionCreateInfo.localizedActionName, name, XR_MAX_LOCALIZED_ACTION_NAME_SIZE);
        actionCreateInfo.actionType = actionType;
        actionCreateInfo.countSubactionPaths = subactionPaths.size();
        actionCreateInfo.subactionPaths = subactionPaths.data();

        auto result = xrCreateAction(xrInput.actionSet, &actionCreateInfo, &xrAction);
        if (XR_FAILED(result)) {
            createActionsSuccessful = false;
            char desc[XR_MAX_RESULT_STRING_SIZE];
            xrResultToString(xrInstance, result, desc);
            std::cerr << "Failed to create Action " << name << ": " << desc << '\n';
        }
    };

    createAction(xrInput.aimPoseAction, "aim-pose", XR_ACTION_TYPE_POSE_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.triggerAction, "trigger", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.squeezeAction, "squeeze", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.aPressAction, "a-press", XR_ACTION_TYPE_BOOLEAN_INPUT, {RIGHT_HAND_PATH});
    createAction(xrInput.bPressAction, "b-press", XR_ACTION_TYPE_BOOLEAN_INPUT, {RIGHT_HAND_PATH});
    createAction(xrInput.xPressAction, "x-press", XR_ACTION_TYPE_BOOLEAN_INPUT, {LEFT_HAND_PATH});
    createAction(xrInput.yPressAction, "y-press", XR_ACTION_TYPE_BOOLEAN_INPUT, {LEFT_HAND_PATH});
    createAction(xrInput.menuPressAction, "menu-press", XR_ACTION_TYPE_BOOLEAN_INPUT, {LEFT_HAND_PATH});
    createAction(xrInput.thumbstickXAction, "thumbstick-x", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.thumbstickYAction, "thumbstick-y", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handAimPoseAction, "hand-aim-pose", XR_ACTION_TYPE_POSE_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handGripPoseAction, "hand-grip-pose", XR_ACTION_TYPE_POSE_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handPinchPoseAction, "hand-pinch-pose", XR_ACTION_TYPE_POSE_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handPokePoseAction, "hand-poke-pose", XR_ACTION_TYPE_POSE_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handPinchValueAction, "hand-pinch-value", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handPinchReadyAction, "hand-pinch-ready", XR_ACTION_TYPE_BOOLEAN_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handGraspValueAction, "hand-grasp-value", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handGraspReadyAction, "hand-grasp-ready", XR_ACTION_TYPE_BOOLEAN_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handAimActivateValueAction, "hand-aim-activate-value", XR_ACTION_TYPE_FLOAT_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});
    createAction(xrInput.handAimActivateReadyAction, "hand-aim-activate-ready", XR_ACTION_TYPE_BOOLEAN_INPUT, {LEFT_HAND_PATH, RIGHT_HAND_PATH});

    if (!createActionsSuccessful) {
        std::cerr << "Creating actions failed!\n";
        return nullptr;
    }

    // Suggest bindings
    XrInteractionProfileSuggestedBinding interactionProfileSuggestedBinding {XR_TYPE_INTERACTION_PROFILE_SUGGESTED_BINDING};
    interactionProfileSuggestedBinding.interactionProfile = createXrPath("/interaction_profiles/oculus/touch_controller");
    std::vector<XrActionSuggestedBinding> suggestedBindings = {{
        {xrInput.aimPoseAction, createXrPath("/user/hand/right/input/aim/pose")},
        {xrInput.aimPoseAction, createXrPath("/user/hand/left/input/aim/pose")},
        {xrInput.triggerAction, createXrPath("/user/hand/right/input/trigger/value")},
        {xrInput.triggerAction, createXrPath("/user/hand/left/input/trigger/value")},
        {xrInput.squeezeAction, createXrPath("/user/hand/left/input/squeeze/value")},
        {xrInput.squeezeAction, createXrPath("/user/hand/right/input/squeeze/value")},
        {xrInput.aPressAction, createXrPath("/user/hand/right/input/a/click")},
        {xrInput.bPressAction, createXrPath("/user/hand/right/input/b/click")},
        {xrInput.xPressAction, createXrPath("/user/hand/left/input/x/click")},
        {xrInput.yPressAction, createXrPath("/user/hand/left/input/y/click")},
        {xrInput.menuPressAction, createXrPath("/user/hand/left/input/menu/click")},
        {xrInput.thumbstickXAction, createXrPath("/user/hand/left/input/thumbstick/x")},
        {xrInput.thumbstickXAction, createXrPath("/user/hand/right/input/thumbstick/x")},
        {xrInput.thumbstickYAction, createXrPath("/user/hand/left/input/thumbstick/y")},
        {xrInput.thumbstickYAction, createXrPath("/user/hand/right/input/thumbstick/y")}
    }};
    interactionProfileSuggestedBinding.countSuggestedBindings = suggestedBindings.size();
    interactionProfileSuggestedBinding.suggestedBindings = suggestedBindings.data();

    if (XR_FAILED(xrSuggestInteractionProfileBindings(xrInstance, &interactionProfileSuggestedBinding))) {
        std::cerr << "Failed to suggest bindings for /interaction_profiles/oculus/touch_controller\n";
        return nullptr;
    }

    // Fails without XR_EXT_hand_interaction, which is optional, so the controller profile stays usable.
    XrInteractionProfileSuggestedBinding handInteractionSuggestedBinding {XR_TYPE_INTERACTION_PROFILE_SUGGESTED_BINDING};
    handInteractionSuggestedBinding.interactionProfile = createXrPath("/interaction_profiles/ext/hand_interaction_ext");
    std::vector<XrActionSuggestedBinding> handInteractionBindings;
    for (const char *hand : {"/user/hand/left", "/user/hand/right"}) {
        const std::string handPath = hand;
        handInteractionBindings.insert(handInteractionBindings.end(), {
            {xrInput.handAimPoseAction, createXrPath((handPath + "/input/aim/pose").c_str())},
            {xrInput.handGripPoseAction, createXrPath((handPath + "/input/grip/pose").c_str())},
            {xrInput.handPinchPoseAction, createXrPath((handPath + "/input/pinch_ext/pose").c_str())},
            {xrInput.handPokePoseAction, createXrPath((handPath + "/input/poke_ext/pose").c_str())},
            {xrInput.handPinchValueAction, createXrPath((handPath + "/input/pinch_ext/value").c_str())},
            {xrInput.handPinchReadyAction, createXrPath((handPath + "/input/pinch_ext/ready_ext").c_str())},
            {xrInput.handGraspValueAction, createXrPath((handPath + "/input/grasp_ext/value").c_str())},
            {xrInput.handGraspReadyAction, createXrPath((handPath + "/input/grasp_ext/ready_ext").c_str())},
            {xrInput.handAimActivateValueAction, createXrPath((handPath + "/input/aim_activate_ext/value").c_str())},
            {xrInput.handAimActivateReadyAction, createXrPath((handPath + "/input/aim_activate_ext/ready_ext").c_str())},
        });
    }
    handInteractionSuggestedBinding.countSuggestedBindings = handInteractionBindings.size();
    handInteractionSuggestedBinding.suggestedBindings = handInteractionBindings.data();

    handInteractionAvailable = XR_SUCCEEDED(xrSuggestInteractionProfileBindings(xrInstance, &handInteractionSuggestedBinding));
    if (!handInteractionAvailable) {
        std::cerr << "Failed to suggest bindings for /interaction_profiles/ext/hand_interaction_ext (is XR_EXT_hand_interaction enabled?)\n";
    }

    // Create pose spaces
    auto createPoseSpaces = [&](XrAction action, std::array<XrSpace, 2> &spaces) -> void {
        for (size_t i = 0; i < xrInput.handPaths.size(); ++i) {
            XrActionSpaceCreateInfo actionSpaceCreateInfo {XR_TYPE_ACTION_SPACE_CREATE_INFO};
            actionSpaceCreateInfo.action = action;
            actionSpaceCreateInfo.subactionPath = xrInput.handPaths[i];
            actionSpaceCreateInfo.poseInActionSpace = {{0.0f, 0.0f, 0.0f, 1.0f}, {0.0f, 0.0f, 0.0f}};
            if (XR_FAILED(xrCreateActionSpace(xrSession, &actionSpaceCreateInfo, &spaces[i]))) {
                std::cerr << "Failed to get create action space for " << fromXrPath(xrInput.handPaths[i]) << '\n';
            };
        }
    };
    createPoseSpaces(xrInput.aimPoseAction, xrInput.aimPoseSpaces);
    createPoseSpaces(xrInput.handAimPoseAction, xrInput.handAimPoseSpaces);
    createPoseSpaces(xrInput.handGripPoseAction, xrInput.handGripPoseSpaces);
    createPoseSpaces(xrInput.handPinchPoseAction, xrInput.handPinchPoseSpaces);
    createPoseSpaces(xrInput.handPokePoseAction, xrInput.handPokePoseSpaces);

    // Attach ActionSet
    XrSessionActionSetsAttachInfo sessionActionSetsAttachInfo {XR_TYPE_SESSION_ACTION_SETS_ATTACH_INFO};
    sessionActionSetsAttachInfo.countActionSets = 1;
    sessionActionSetsAttachInfo.actionSets = &xrInput.actionSet;
    if (XR_FAILED(xrAttachSessionActionSets(xrSession, &sessionActionSetsAttachInfo))) {
        std::cerr << "Failed to attach ActionSet to session\n";
        return nullptr;
    }

    // Report bindings
    XrInteractionProfileState interactionProfile = {XR_TYPE_INTERACTION_PROFILE_STATE, 0, 0};
    for (const auto path : xrInput.handPaths) {
        if (XR_FAILED(xrGetCurrentInteractionProfile(rlGetXRSession(), path, &interactionProfile))) {
            std::cerr << "Failed to get interaction profile for " << fromXrPath(path) << '\n';
            return nullptr;
        }
        if (interactionProfile.interactionProfile) {
            std::cout << "Interaction profile for " << fromXrPath(path) << " is " << fromXrPath(interactionProfile.interactionProfile) << '\n';
        }
    }

    xrInputReady = true;
    return &xrInput;
}

struct SqueakXrActionStates {
    XrPosef aimPoses[2];
    float triggers[2];
    float squeeze[2];
    bool a;
    bool b;
    bool x;
    bool y;
    bool menu;
    float thumbstickX[2];
    float thumbstickY[2];
    XrPosef handAimPoses[2];
    XrPosef handGripPoses[2];
    XrPosef handPinchPoses[2];
    XrPosef handPokePoses[2];
    float handPinchValues[2];
    float handGraspValues[2];
    float handAimActivateValues[2];
    bool handPinchReady[2];
    bool handGraspReady[2];
    bool handAimActivateReady[2];
    XrHandTrackingAimStateFB handTrackingAim[2];
};

SqueakXrActionStates actionStates;

void locateHandTrackingAim(XrHandTrackingAimStateFB (&aimStates)[2], XrTime time);

extern "C" SqueakXrActionStates pollActions() {
    if (!xrInputReady) return actionStates;

    const auto time = rlOpenXRGetTime(); // alternatively rlGetPredictedDisplayTime()
    const auto session = rlGetXRSession();

    XrActiveActionSet activeActionSet {};
    activeActionSet.actionSet = xrInput.actionSet;
    activeActionSet.subactionPath = XR_NULL_PATH;
    XrActionsSyncInfo actionsSyncInfo {XR_TYPE_ACTIONS_SYNC_INFO};
    actionsSyncInfo.countActiveActionSets = 1;
    actionsSyncInfo.activeActionSets = &activeActionSet;
    if (XR_FAILED(xrSyncActions(session, &actionsSyncInfo))) {
        std::cerr << "Failed to sync Actions\n";
    }

    XrActionStateGetInfo actionStateGetInfo {XR_TYPE_ACTION_STATE_GET_INFO};

    auto pollPose = [&](XrAction action, XrSpace space, XrPosef &pose, const char *name) -> void {
        XrActionStatePose state {XR_TYPE_ACTION_STATE_POSE};
        actionStateGetInfo.action = action;
        if (XR_FAILED(xrGetActionStatePose(session, &actionStateGetInfo, &state))) {
            std::cerr << "Failed to get action state of " << name << " for " << fromXrPath(actionStateGetInfo.subactionPath) << "\n";
            return;
        }
        if (!state.isActive) return;

        XrSpaceLocation spaceLocation {XR_TYPE_SPACE_LOCATION};
        if (XR_FAILED(xrLocateSpace(space, rlGetPlaySpace(), time, &spaceLocation))) {
            std::cerr << "Failed to locate space of " << name << " for " << fromXrPath(actionStateGetInfo.subactionPath) << "\n";
            return;
        }
        if (((spaceLocation.locationFlags & XR_SPACE_LOCATION_POSITION_VALID_BIT) != 0)
            && ((spaceLocation.locationFlags & XR_SPACE_LOCATION_ORIENTATION_VALID_BIT) != 0)) {
            pose = spaceLocation.pose;
        }
    };

    auto pollFloat = [&](XrAction action, float &value, const char *name) -> void {
        XrActionStateFloat state {XR_TYPE_ACTION_STATE_FLOAT};
        actionStateGetInfo.action = action;
        if (XR_SUCCEEDED(xrGetActionStateFloat(session, &actionStateGetInfo, &state))) {
            value = state.currentState;
        } else {
            std::cerr << "Failed to get action state of " << name << "\n";
        }
    };

    auto pollBoolean = [&](XrAction action, bool &value, const char *name) -> void {
        XrActionStateBoolean state {XR_TYPE_ACTION_STATE_BOOLEAN};
        actionStateGetInfo.action = action;
        if (XR_SUCCEEDED(xrGetActionStateBoolean(session, &actionStateGetInfo, &state))) {
            value = state.currentState;
        } else {
            std::cerr << "Failed to get action state of " << name << "\n";
        }
    };

    for (size_t i = 0; i < xrInput.handPaths.size(); ++i) {
        actionStateGetInfo.subactionPath = xrInput.handPaths[i];

        pollPose(xrInput.aimPoseAction, xrInput.aimPoseSpaces[i], actionStates.aimPoses[i], "aim-pose");

        // trigger
        actionStateGetInfo.action = xrInput.triggerAction;
        if (XR_SUCCEEDED(xrGetActionStateFloat(session, &actionStateGetInfo, &xrInput.triggerState[i]))) {
            actionStates.triggers[i] = xrInput.triggerState[i].currentState;
        } else {
            std::cerr << "Failed to get action state of trigger\n";
        }

        // squeeze
        actionStateGetInfo.action = xrInput.squeezeAction;
        if (XR_SUCCEEDED(xrGetActionStateFloat(session, &actionStateGetInfo, &xrInput.squeezeState[i]))) {
            actionStates.squeeze[i] = xrInput.squeezeState[i].currentState;
        } else {
            std::cerr << "Failed to get action state of squeeze\n";
        }

        if (i == 0) {
            // x
            actionStateGetInfo.action = xrInput.xPressAction;
            if (XR_SUCCEEDED(
                    xrGetActionStateBoolean(session, &actionStateGetInfo, &xrInput.xPressState))) {
                actionStates.x = xrInput.xPressState.currentState;
            } else {
                std::cerr << "Failed to get action state of x\n";
            }

            // y
            actionStateGetInfo.action = xrInput.yPressAction;
            if (XR_SUCCEEDED(
                    xrGetActionStateBoolean(session, &actionStateGetInfo, &xrInput.yPressState))) {
                actionStates.y = xrInput.yPressState.currentState;
            } else {
                std::cerr << "Failed to get action state of y\n";
            }

            // menu
            actionStateGetInfo.action = xrInput.menuPressAction;
            if (XR_SUCCEEDED(xrGetActionStateBoolean(session, &actionStateGetInfo,
                                                     &xrInput.menuPressState))) {
                actionStates.menu = xrInput.menuPressState.currentState;
            } else {
                std::cerr << "Failed to get action state of menu\n";

            }
        }

        if (i == 1) {
            // a
            actionStateGetInfo.action = xrInput.aPressAction;
            if (XR_SUCCEEDED(xrGetActionStateBoolean(session, &actionStateGetInfo, &xrInput.aPressState))) {
                actionStates.a = xrInput.aPressState.currentState;
            } else {
                std::cerr << "Failed to get action state of a\n";
            }

            // b
            actionStateGetInfo.action = xrInput.bPressAction;
            if (XR_SUCCEEDED(xrGetActionStateBoolean(session, &actionStateGetInfo, &xrInput.bPressState))) {
                actionStates.b = xrInput.bPressState.currentState;
            } else {
                std::cerr << "Failed to get action state of b\n";
            }
        }

        // thumbstickX
        actionStateGetInfo.action = xrInput.thumbstickXAction;
        if (XR_SUCCEEDED(xrGetActionStateFloat(session, &actionStateGetInfo, &xrInput.thumbstickXState[i]))) {
            actionStates.thumbstickX[i] = xrInput.thumbstickXState[i].currentState;
        } else {
            std::cerr << "Failed to get action state of thumbstickX\n";
        }

        // thumbstickY
        actionStateGetInfo.action = xrInput.thumbstickYAction;
        if (XR_SUCCEEDED(xrGetActionStateFloat(session, &actionStateGetInfo, &xrInput.thumbstickYState[i]))) {
            actionStates.thumbstickY[i] = xrInput.thumbstickYState[i].currentState;
        } else {
            std::cerr << "Failed to get action state of thumbstickY\n";
        }

        pollPose(xrInput.handAimPoseAction, xrInput.handAimPoseSpaces[i], actionStates.handAimPoses[i], "hand-aim-pose");
        pollPose(xrInput.handGripPoseAction, xrInput.handGripPoseSpaces[i], actionStates.handGripPoses[i], "hand-grip-pose");
        pollPose(xrInput.handPinchPoseAction, xrInput.handPinchPoseSpaces[i], actionStates.handPinchPoses[i], "hand-pinch-pose");
        pollPose(xrInput.handPokePoseAction, xrInput.handPokePoseSpaces[i], actionStates.handPokePoses[i], "hand-poke-pose");
        pollFloat(xrInput.handPinchValueAction, actionStates.handPinchValues[i], "hand-pinch-value");
        pollBoolean(xrInput.handPinchReadyAction, actionStates.handPinchReady[i], "hand-pinch-ready");
        pollFloat(xrInput.handGraspValueAction, actionStates.handGraspValues[i], "hand-grasp-value");
        pollBoolean(xrInput.handGraspReadyAction, actionStates.handGraspReady[i], "hand-grasp-ready");
        pollFloat(xrInput.handAimActivateValueAction, actionStates.handAimActivateValues[i], "hand-aim-activate-value");
        pollBoolean(xrInput.handAimActivateReadyAction, actionStates.handAimActivateReady[i], "hand-aim-activate-ready");
    }

    locateHandTrackingAim(actionStates.handTrackingAim, time);

    return actionStates;
}

struct SqueakXrHandJoints {
    XrHandJointLocationEXT leftJointLocations[XR_HAND_JOINT_COUNT_EXT];
    XrHandJointLocationEXT rightJointLocations[XR_HAND_JOINT_COUNT_EXT];
    XrBool32 leftIsActive;
    XrBool32 rightIsActive;
};

SqueakXrHandJoints xrHandJoints;
XrHandTrackerEXT xrHandTracker[2] = {XR_NULL_HANDLE, XR_NULL_HANDLE};
XrHandJointLocationsEXT xrHandJointLocations[2];
PFN_xrLocateHandJointsEXT pfnLocateHandJoints = nullptr;

extern "C" bool initXrHandTracking() {
    auto xrInstance = rlGetXRInstance();
    auto xrSession = rlGetXRSession();
    auto xrSystemId = rlGetSystemId();

    XrSystemHandTrackingPropertiesEXT handTrackingProperties {
        .type = XR_TYPE_SYSTEM_HAND_TRACKING_PROPERTIES_EXT,
    };
    XrSystemProperties systemProperties {
        .type = XR_TYPE_SYSTEM_PROPERTIES,
        .next = &handTrackingProperties,
    };
    if (XR_FAILED(xrGetSystemProperties(xrInstance, xrSystemId, &systemProperties))) {
        std::cerr << "Failed to get system properties for hand tracking\n";
        return false;
    }

    if (!handTrackingProperties.supportsHandTracking) {
        std::cerr << "System does not support hand tracking\n";
        return false;
    }

    PFN_xrCreateHandTrackerEXT pfnCreateHandTrackerExt = nullptr;
    if (XR_FAILED(xrGetInstanceProcAddr(xrInstance, "xrCreateHandTrackerEXT", reinterpret_cast<PFN_xrVoidFunction*>(&pfnCreateHandTrackerExt)))) {
        std::cerr << "Failed to retrieve function pointer for xrCreateHandTrackerEXT (is XR_EXT_hand_tracking enabled?)\n";
        return false;
    }

    if (XR_FAILED(xrGetInstanceProcAddr(xrInstance, "xrLocateHandJointsEXT", reinterpret_cast<PFN_xrVoidFunction*>(&pfnLocateHandJoints)))) {
        std::cerr << "Failed to retrieve function pointer for xrLocateHandJointsEXT\n";
        return false;
    }

    const XrHandEXT hands[2] = {XR_HAND_LEFT_EXT, XR_HAND_RIGHT_EXT};
    XrHandJointLocationEXT *jointLocations[2] = {xrHandJoints.leftJointLocations, xrHandJoints.rightJointLocations};
    for (size_t i = 0; i < 2; ++i) {
        XrHandTrackerCreateInfoEXT createInfo {
            .type = XR_TYPE_HAND_TRACKER_CREATE_INFO_EXT,
            .hand = hands[i],
            .handJointSet = XR_HAND_JOINT_SET_DEFAULT_EXT,
        };
        if (XR_FAILED(pfnCreateHandTrackerExt(xrSession, &createInfo, &xrHandTracker[i]))) {
            std::cerr << "Failed to create hand tracker for " << fromXrPath(xrInput.handPaths[i]) << "\n";
            xrHandTracker[0] = xrHandTracker[1] = XR_NULL_HANDLE;
            return false;
        }

        xrHandJointLocations[i] = {
            .type = XR_TYPE_HAND_JOINT_LOCATIONS_EXT,
            .jointCount = XR_HAND_JOINT_COUNT_EXT,
            .jointLocations = jointLocations[i],
        };
    }

    // rlOpenXR enables every extension the runtime offers that we use.
    handTrackingAimAvailable = isInstanceExtensionOffered(XR_FB_HAND_TRACKING_AIM_EXTENSION_NAME);
    return true;
}

void locateHandTrackingAim(XrHandTrackingAimStateFB (&aimStates)[2], XrTime time) {
    if (!handTrackingAimAvailable || pfnLocateHandJoints == nullptr) return;

    XrHandJointsLocateInfoEXT locateInfo {
            .type = XR_TYPE_HAND_JOINTS_LOCATE_INFO_EXT,
            .baseSpace = rlGetPlaySpace(),
            .time = time,
    };

    for (size_t i = 0; i < 2; ++i) {
        if (xrHandTracker[i] == XR_NULL_HANDLE) continue;

        XrHandJointLocationEXT jointLocations[XR_HAND_JOINT_COUNT_EXT];
        aimStates[i] = {XR_TYPE_HAND_TRACKING_AIM_STATE_FB};
        XrHandJointLocationsEXT locations {
            .type = XR_TYPE_HAND_JOINT_LOCATIONS_EXT,
            .next = &aimStates[i],
            .jointCount = XR_HAND_JOINT_COUNT_EXT,
            .jointLocations = jointLocations,
        };
        if (XR_FAILED(pfnLocateHandJoints(xrHandTracker[i], &locateInfo, &locations))) {
            std::cerr << "Failed to retrieve hand tracking aim state\n";
            aimStates[i] = {XR_TYPE_HAND_TRACKING_AIM_STATE_FB};
        }
        aimStates[i].next = nullptr;
    }
}

extern "C" bool isXrHandInteractionAvailable() {
    return xrInputReady && handInteractionAvailable;
}

extern "C" bool isXrHandTrackingAimAvailable() {
    return xrInputReady && handTrackingAimAvailable && pfnLocateHandJoints != nullptr;
}

extern "C" SqueakXrHandJoints pollHandJoints() {
    if (!xrInputReady || pfnLocateHandJoints == nullptr) return xrHandJoints;

    const auto time = rlOpenXRGetTime(); // alternatively rlGetPredictedDisplayTime()

    XrHandJointsLocateInfoEXT locateInfo {
            .type = XR_TYPE_HAND_JOINTS_LOCATE_INFO_EXT,
            .baseSpace = rlGetPlaySpace(),
            .time = time,
    };

    XrBool32 *isActive[2] = {&xrHandJoints.leftIsActive, &xrHandJoints.rightIsActive};
    for (size_t i = 0; i < 2; ++i) {
        if (xrHandTracker[i] == XR_NULL_HANDLE) continue;

        const auto result = pfnLocateHandJoints(xrHandTracker[i], &locateInfo, &xrHandJointLocations[i]);
        if (XR_FAILED(result)) {
            std::cerr << "Failed to retrieve hand joint locations (" << result << ")\n";
        }
        *isActive[i] = XR_SUCCEEDED(result) && xrHandJointLocations[i].isActive;
    }

    return xrHandJoints;
}

// Forgets all handles without destroying them: xrDestroyInstance (rlOpenXRShutdown) already
// destroyed them, and destroying stale handles is undefined behavior.
extern "C" void releaseXrInput() {
    xrInputReady = false;
    handInteractionAvailable = false;
    handTrackingAimAvailable = false;
    xrInput = {};
    xrHandTracker[0] = xrHandTracker[1] = XR_NULL_HANDLE;
    xrHandJoints = {};
    pfnLocateHandJoints = nullptr;
}
