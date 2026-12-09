cmake_minimum_required ( VERSION 2.8 )
project(Jorge)

set(CMAKE_CXX_STANDARD 11)

include_directories(include/)

# The bundled LuaJIT 2.0.3 only targets x86. JORGE_SYSTEM_LUAJIT=ON links the
# system LuaJIT (2.1+, found via pkg-config) instead, which also supports arm64.
option(JORGE_SYSTEM_LUAJIT "Use the system LuaJIT instead of libs/luajit" OFF)
if(JORGE_SYSTEM_LUAJIT)
  find_package(PkgConfig REQUIRED)
  pkg_check_modules(LUAJIT REQUIRED luajit)
  include_directories(${LUAJIT_INCLUDE_DIRS})
  link_directories(${LUAJIT_LIBRARY_DIRS})
  set(JORGE_LUA_LIB ${LUAJIT_LIBRARIES})
else()
  add_subdirectory(libs/luajit)
  include_directories(libs/luajit/src)
  set(JORGE_LUA_LIB liblua)
endif()

add_subdirectory(libs/sqlite)
include_directories(libs/sqlite)

file(REMOVE_RECURSE ${CMAKE_BINARY_DIR}jorgeScripts)
file(COPY jorgeScripts DESTINATION .)

set(SOURCE_FILES main.cpp jorgeLua.cpp jorgeNetwork.cpp)
#add_executable(SpacInvaders ${SOURCE_FILES} ${CMAKE_CURRENT_SOURCE_DIR}/resources/meta/Program.rc)
add_executable(Jorge ${SOURCE_FILES})

target_link_libraries(Jorge ${JORGE_LUA_LIB} sqlite3 pthread)

