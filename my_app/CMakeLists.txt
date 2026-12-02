# SPDX-License-Identifier: Apache-2.0

cmake_minimum_required(VERSION 3.20.0)
set(ZEPHYR_EXTRA_MODULES "${CMAKE_SOURCE_DIR}/../modules/my_drivers/mcp9808")
find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})
project(my_app)

target_sources(app PRIVATE src/main.c)

zephyr_library_sources_ifdef(CONFIG_MCP9808
    "${CMAKE_SOURCE_DIR}/../modules/my_drivers/mcp9808")

if(CONFIG_MCP9808)
  zephyr_include_directories("${CMAKE_SOURCE_DIR}/../modules/my_drivers/mcp9808")
endif()
