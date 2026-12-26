# In its own directory so that the optimisation flags stay limited to this target.
if(MSVC)
    string(REGEX REPLACE "/RTC[1csu]+" "" CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG}")
endif()

add_library(squeakxrphysics OBJECT ../src/physics.cpp)
target_link_libraries(squeakxrphysics PRIVATE Jolt)
target_compile_options(squeakxrphysics PRIVATE ${PHYSICS_OPTIMIZATION_FLAGS})
if(NOT MSVC)
    # Jolt is built without RTTI, so classes derived from its own must be too.
    target_compile_options(squeakxrphysics PRIVATE -fno-rtti)
endif()

add_executable(physicscheck EXCLUDE_FROM_ALL ../test/physicscheck.cpp)
target_link_libraries(physicscheck PRIVATE squeakxrphysics)
