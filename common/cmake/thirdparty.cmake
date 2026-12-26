include(FetchContent)

# ==== local repository overrides ====

cmake_path(SET DEV_PROPERTIES_FILE NORMALIZE "${CMAKE_CURRENT_LIST_DIR}/../../dev.properties")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${DEV_PROPERTIES_FILE}")
if(EXISTS "${DEV_PROPERTIES_FILE}")
    file(STRINGS "${DEV_PROPERTIES_FILE}" DEV_PROPERTIES_LINES)
    foreach(line IN LISTS DEV_PROPERTIES_LINES)
        if(line MATCHES "^[ \t]*([A-Za-z0-9_]+)[ \t]*=[ \t]*(.+)$")
            set(key "${CMAKE_MATCH_1}")
            string(STRIP "${CMAKE_MATCH_2}" value)

            if(key STREQUAL "rlOpenXRRepo" AND NOT LOCAL_RLOPENXR_SOURCE)
                set(LOCAL_RLOPENXR_SOURCE "${value}")
            elseif(key STREQUAL "raylibRepo" AND NOT LOCAL_RAYLIB_SOURCE)
                set(LOCAL_RAYLIB_SOURCE "${value}")
            elseif(key STREQUAL "opensmalltalkvmRepo" AND NOT LOCAL_OPENSMALLTALKVM_SOURCE)
                set(LOCAL_OPENSMALLTALKVM_SOURCE "${value}")
            endif()
        endif()
    endforeach()
endif()

foreach(dep RLOPENXR RAYLIB OPENSMALLTALKVM)
    if(LOCAL_${dep}_SOURCE)
        message(STATUS "Using local source for ${dep}: ${LOCAL_${dep}_SOURCE}")
    endif()
endforeach()

# Adapted from https://github.com/Bigfoot71/raymob/blob/5606e6593083fb0ebb1525d8088de4c0156be674/app/src/main/cpp/deps/raylib/CMakeLists.txt

# ==== raylib ====

if(LOCAL_RAYLIB_SOURCE)
    set(FETCHCONTENT_SOURCE_DIR_RAYLIB "${LOCAL_RAYLIB_SOURCE}")
endif()

FetchContent_Declare(raylib
    GIT_REPOSITORY https://github.com/leogeier/raylib.git
    GIT_TAG squeakxr
    SOURCE_SUBDIR ignoreCmakeLists
)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

FetchContent_MakeAvailable(raylib)

set(RAYLIB_SOURCE_DIR "${raylib_SOURCE_DIR}/src")

set(RAYLIB_SOURCES
    ${RAYLIB_SOURCE_DIR}/rcore.c
    ${RAYLIB_SOURCE_DIR}/rmodels.c
    ${RAYLIB_SOURCE_DIR}/rshapes.c
    ${RAYLIB_SOURCE_DIR}/rtext.c
    ${RAYLIB_SOURCE_DIR}/rtextures.c
    ${RAYLIB_SOURCE_DIR}/raudio.c
    ${RAYLIB_SOURCE_DIR}/utils.c
)

if(ENABLE_ANDROID)
    list(APPEND RAYLIB_SOURCES ${ANDROID_NDK}/sources/android/native_app_glue/android_native_app_glue.c)
endif()

add_library(raylib OBJECT ${RAYLIB_SOURCES})

set_property(TARGET raylib PROPERTY POSITION_INDEPENDENT_CODE ON)


if(ENABLE_ANDROID)
  # Include headers directory for android_native_app_glue.c
  target_include_directories(raylib PRIVATE ${ANDROID_NDK}/sources/android/native_app_glue/)
endif()

target_include_directories(raylib INTERFACE ${RAYLIB_SOURCE_DIR})

# Add android_native_app_glue.c to the source files
#list(APPEND SOURCES ${ANDROID_NDK}/sources/android/native_app_glue/android_native_app_glue.c)

if(ENABLE_ANDROID)
  # Define compiler macros for raylib
  target_compile_definitions(raylib PUBLIC PLATFORM_ANDROID __ANDROID__)

  # Add specific compilation options based on target Android architecture
  if(CMAKE_ANDROID_ARCH_ABI STREQUAL "armeabi-v7a")
      set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -mfloat-abi=softfp -mfpu=vfpv3-d16")
  elseif(CMAKE_ANDROID_ARCH_ABI STREQUAL "arm64-v8a")
      set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -mfix-cortex-a53-835769")
  endif()
else()
  # SteamVR's OpenGL binding reports min 4.3.0 in xrGetOpenGLGraphicsRequirementsKHR
  # and its compositor copies the swapchain texture with glCopyImageSubData, core in
  # 4.3. Without this rlgl defaults to 3.3, every OpenXR call succeeds, and the
  # headset stays blank while the desktop mirror shows the frame.
  # macOS only supports up to 4.1, so flat builds stay on raylib's default (3.3).
  target_compile_definitions(raylib PUBLIC PLATFORM_DESKTOP_GLFW)
  if(ENABLE_RLOPENXR)
    target_compile_definitions(raylib PUBLIC GRAPHICS_API_OPENGL_43)
  endif()
  set(GLFW_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
  set(GLFW_BUILD_TESTS OFF CACHE BOOL "" FORCE)
  set(GLFW_BUILD_DOCS OFF CACHE BOOL "" FORCE)
  set(GLFW_INSTALL OFF CACHE BOOL "" FORCE)
  add_subdirectory(${RAYLIB_SOURCE_DIR}/external/glfw ${CMAKE_BINARY_DIR}/glfw)
endif()

# Link required libraries to raylib
if(WIN32)
    target_link_libraries(raylib winmm gdi32 opengl32)
else()
    target_link_libraries(raylib dl m c)
endif()

if(ENABLE_ANDROID)
  target_link_libraries(raylib android log EGL OpenSLES)
else()
  target_link_libraries(raylib glfw)
endif()

if(ENABLE_ANDROID)
  # Additional configuration depending on the desired OpenGL version
  set(GL_VERSION "ES30")

  if(GL_VERSION STREQUAL "ES20")
      message(WARNING "Using OpenGL ES 2.0, are you sure that this is right?")
      target_compile_definitions(raylib PUBLIC GRAPHICS_API_OPENGL_ES2)
      target_link_libraries(raylib GLESv2)
  elseif(GL_VERSION STREQUAL "ES30" OR GL_VERSION STREQUAL "ES31" OR GL_VERSION STREQUAL "ES32")
      message("Using OpenGL ES 3.0")
      target_compile_definitions(raylib PUBLIC GRAPHICS_API_OPENGL_ES3)
      target_link_libraries(raylib GLESv3)
  elseif(GL_VERSION)
      message(FATAL_ERROR "OpenGL version is defined to unhandled value: '${GL_VERSION}'")
  else()
      message(FATAL_ERROR "OpenGL version is not defined")
  endif()

  # Add library-specific binding option
  target_link_options(raylib PRIVATE "-u ANativeActivity_onCreate")
endif()

# ==== rlOpenXR ====

if(ENABLE_RLOPENXR)
    if(LOCAL_RLOPENXR_SOURCE)
        set(FETCHCONTENT_SOURCE_DIR_RLOPENXR "${LOCAL_RLOPENXR_SOURCE}")
    endif()

    FetchContent_Declare(rlOpenXR
            GIT_REPOSITORY https://github.com/leogeier/rlopenxr
            GIT_TAG squeakxr-win32
    #        SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/rlOpenXR"
    )

    FetchContent_MakeAvailable(rlOpenXR)
endif()

# ==== Jolt Physics ====

FetchContent_Declare(JoltPhysics
    GIT_REPOSITORY https://github.com/jrouwe/JoltPhysics.git
    GIT_TAG v5.7.0
    GIT_SHALLOW TRUE
    SOURCE_SUBDIR Build
)

# 32 bits each for the layers and the mask of a body. Jolt declares this as a
# cache variable, which would silently override a normal one.
set(OBJECT_LAYER_BITS 64 CACHE STRING "Number of bits in ObjectLayer" FORCE)

foreach(option
    ENABLE_ALL_WARNINGS
    INTERPROCEDURAL_OPTIMIZATION
    GENERATE_DEBUG_SYMBOLS
    USE_STATIC_MSVC_RUNTIME_LIBRARY
    DEBUG_RENDERER_IN_DEBUG_AND_RELEASE
    PROFILER_IN_DEBUG_AND_RELEASE
    FLOATING_POINT_EXCEPTIONS_ENABLED
    ENABLE_OBJECT_STREAM
    ENABLE_INSTALL
    JPH_USE_DX12
    JPH_USE_VK
    JPH_USE_MTL
    JPH_USE_CPU_COMPUTE
)
    set(${option} OFF CACHE BOOL "" FORCE)
endforeach()

# An unoptimised Jolt is about 30 times slower, too slow for the step rate.
if(MSVC)
    set(PHYSICS_OPTIMIZATION_FLAGS /O2 /Ob2)
    # /RTC1 conflicts with /O2. Jolt's directory copies the flags when it is added.
    set(CXX_FLAGS_DEBUG_BACKUP "${CMAKE_CXX_FLAGS_DEBUG}")
    string(REGEX REPLACE "/RTC[1csu]+" "" CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG}")
else()
    set(PHYSICS_OPTIMIZATION_FLAGS -O3)
endif()

FetchContent_MakeAvailable(JoltPhysics)
target_compile_options(Jolt PRIVATE ${PHYSICS_OPTIMIZATION_FLAGS})

if(MSVC)
    set(CMAKE_CXX_FLAGS_DEBUG "${CXX_FLAGS_DEBUG_BACKUP}")
endif()
