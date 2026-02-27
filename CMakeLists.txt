# SPDX-License-Identifier: Apache-2.0

cmake_minimum_required(VERSION 3.20.0)

find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})

project(AppRemote)

if(CONFIG_BOARD STREQUAL "native_posix" OR CONFIG_BOARD STREQUAL "native_sim")

message(STATUS "Native build detected, building the GUI")

# We are no longer linked with the library, but will dlopen it at runtime
else()
        message(STATUS "Embedded build detected")
endif()


target_sources(app PRIVATE
	src/main.c
	src/bluetooth.c
)

target_compile_options(app PRIVATE -Werror -D_DEFAULT_SOURCE)

set(DTS_ROOT "dts")

