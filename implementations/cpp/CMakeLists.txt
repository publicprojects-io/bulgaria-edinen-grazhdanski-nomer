cmake_minimum_required(VERSION 3.16)

project(bulgaria_edinen_grazhdanski_nomer
  VERSION 0.1.0
  DESCRIPTION "Validate the Uniform Civil Number (EGN) of Bulgaria"
  HOMEPAGE_URL "https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::bulgaria_edinen_grazhdanski_nomer to get the include path and C++17.
add_library(bulgaria_edinen_grazhdanski_nomer INTERFACE)
add_library(publicprojects::bulgaria_edinen_grazhdanski_nomer ALIAS bulgaria_edinen_grazhdanski_nomer)
target_include_directories(bulgaria_edinen_grazhdanski_nomer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(bulgaria_edinen_grazhdanski_nomer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(bulgaria_edinen_grazhdanski_nomer CONFIG REQUIRED) provides publicprojects::bulgaria_edinen_grazhdanski_nomer.
install(TARGETS bulgaria_edinen_grazhdanski_nomer EXPORT bulgaria_edinen_grazhdanski_nomer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT bulgaria_edinen_grazhdanski_nomer-targets
  FILE bulgaria_edinen_grazhdanski_nomerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/bulgaria_edinen_grazhdanski_nomer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_bulgaria_edinen_grazhdanski_nomer tests/test_bulgaria_edinen_grazhdanski_nomer.cpp tests/second_unit.cpp)
    target_link_libraries(test_bulgaria_edinen_grazhdanski_nomer PRIVATE publicprojects::bulgaria_edinen_grazhdanski_nomer)
    set_target_properties(test_bulgaria_edinen_grazhdanski_nomer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_bulgaria_edinen_grazhdanski_nomer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_bulgaria_edinen_grazhdanski_nomer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_bulgaria_edinen_grazhdanski_nomer COMMAND test_bulgaria_edinen_grazhdanski_nomer)
  endif()
endif()
