cmake_minimum_required(VERSION 3.22.1)

project("squeakxrnative")

# Lets editors find the compile flags. Visual Studio generators do not support it.
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
if(CMAKE_GENERATOR MATCHES "Makefiles|Ninja")
  file(CREATE_LINK ${CMAKE_BINARY_DIR}/compile_commands.json ${CMAKE_CURRENT_LIST_DIR}/../compile_commands.json
    RESULT COMPILE_COMMANDS_LINK SYMBOLIC)
endif()

set(CMAKE_CXX_STANDARD 20)

set(ENABLE_RLOPENXR ON CACHE BOOL "Whether to compile with rlOpenXR")
set(ENABLE_ANDROID OFF)

if(WIN32)
    foreach(config DEBUG RELEASE RELWITHDEBINFO MINSIZEREL)
        set(CMAKE_RUNTIME_OUTPUT_DIRECTORY_${config} ${CMAKE_BINARY_DIR})
    endforeach()
endif()

include(../common/squeakxrnative.cmake)

set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS ON)
