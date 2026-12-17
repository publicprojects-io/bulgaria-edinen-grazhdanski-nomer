# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(bulgaria_edinen_grazhdanski_nomer LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(bulgaria_edinen_grazhdanski_nomer STATIC src/bulgaria_edinen_grazhdanski_nomer.c)
target_include_directories(bulgaria_edinen_grazhdanski_nomer PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(bulgaria_edinen_grazhdanski_nomer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_bulgaria_edinen_grazhdanski_nomer tests/test_bulgaria_edinen_grazhdanski_nomer.c)
  target_link_libraries(test_bulgaria_edinen_grazhdanski_nomer PRIVATE bulgaria_edinen_grazhdanski_nomer)
  if(NOT MSVC)
    target_compile_options(test_bulgaria_edinen_grazhdanski_nomer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_bulgaria_edinen_grazhdanski_nomer COMMAND test_bulgaria_edinen_grazhdanski_nomer)
endif()
