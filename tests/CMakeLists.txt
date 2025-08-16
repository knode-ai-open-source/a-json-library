cmake_minimum_required(VERSION 3.20)
project(a_json_library_tests LANGUAGES C)

# Unified variant selector (applies to all dependencies)
set(A_BUILD_VARIANT "debug" CACHE STRING "Build variant for a_json_library and dependencies")
set_property(CACHE A_BUILD_VARIANT PROPERTY STRINGS debug memory coverage static shared)

# Find the main package (will transitively bring in a_memory_library and the-macro-library)
find_package(a_json_library CONFIG REQUIRED)

# Test executable
add_executable(test_ajson src/test_ajson.c)
set_target_properties(test_ajson PROPERTIES
    C_STANDARD 99
    C_STANDARD_REQUIRED YES
)

target_link_libraries(test_ajson PRIVATE a_json_library::a_json_library)

# Link math library on Unix if available
find_library(M_LIB m)
if(M_LIB)
    target_link_libraries(test_ajson PRIVATE ${M_LIB})
endif()

# Compiler warnings
if(MSVC)
    target_compile_options(test_ajson PRIVATE /W4)
else()
    target_compile_options(test_ajson PRIVATE -Wall -Wextra -Wpedantic)
endif()

# Enable and register tests
enable_testing()
add_test(NAME test_ajson COMMAND test_ajson)
