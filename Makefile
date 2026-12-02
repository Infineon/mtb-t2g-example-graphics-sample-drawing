################################################################################
# \file Makefile
# \version 1.0
#
# \brief
# Top-level application make file.
#
################################################################################
# \copyright
# Copyright 2018-2024, Cypress Semiconductor Corporation (an Infineon company)
# SPDX-License-Identifier: Apache-2.0
# 
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
# 
#     http://www.apache.org/licenses/LICENSE-2.0
# 
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
################################################################################


################################################################################
# Basic Configuration
################################################################################

# Type of ModusToolbox Makefile Options include:
#
# COMBINED    -- Top Level Makefile usually for single standalone application
# APPLICATION -- Top Level Makefile usually for multi project application
# PROJECT     -- Project Makefile under Application
#
MTB_TYPE=COMBINED

# Target board/hardware (BSP).
# To change the target, it is recommended to use the Library manager
# ('make library-manager' from command line), which will also update Eclipse IDE launch
# configurations.
TARGET=KIT_T2G_C-2D-6M_LITE

# Name of application (used to derive name of final linked file).
#
# If APPNAME is edited, ensure to update or regenerate launch
# configurations for your IDE.
APPNAME=mtb-t2g-example-graphics-sample-drawing

# Name of toolchain to use. Options include:
#
# GCC_ARM -- GCC provided with ModusToolbox software
# ARM     -- ARM Compiler (must be installed separately)
# IAR     -- IAR Compiler (must be installed separately)
#
# See also: CY_COMPILER_PATH below
TOOLCHAIN=GCC_ARM

# Default build configuration. Options include:
#
# Debug -- build with minimal optimizations, focus on debugging.
# Release -- build with full optimizations
# Custom -- build with custom configuration, set the optimization flag in CFLAGS
#
# If CONFIG is manually edited, ensure to update or regenerate launch configurations
# for your IDE.
CONFIG=Debug

# If set to "true" or "1", display full command-lines when building.
VERBOSE=

## Show a hint to perform the initial Qt for MCUs export if not already done
ifeq ($(wildcard QtMCUs/QulExport.mk),)
$(warning It does not seem like Qt for MCUs was integrated into the project. \
 Run 'make export_qmlproject' to setup Qt for MCUs in this project.)
endif


################################################################################
# Advanced Configuration
################################################################################

# Enable optional code that is ordinarily disabled by default.
#
# Available components depend on the specific targeted hardware and firmware
# in use. In general, if you have
#
#    COMPONENTS=foo bar
#
# ... then code in directories named COMPONENT_foo and COMPONENT_bar will be
# added to the build
#
COMPONENTS=

# Like COMPONENTS, but disable optional code that was enabled by default.
DISABLE_COMPONENTS=

# By default the build system automatically looks in the Makefile's directory
# tree for source code and builds it. The SOURCES variable can be used to
# manually add source code to the build process from a location not searched
# by default, or otherwise not found by the build system.
SOURCES=

# Like SOURCES, but for include directories. Value should be paths to
# directories (without a leading -I).
INCLUDES=

# Add additional defines to the build process (without a leading -D).
DEFINES=

# Select softfp or hardfp floating point. Default is softfp.
VFP_SELECT=

# Additional / custom C compiler flags.
#
# NOTE: Includes and defines should use the INCLUDES and DEFINES variable
# above.
CFLAGS=

# Additional / custom C++ compiler flags.
#
# NOTE: Includes and defines should use the INCLUDES and DEFINES variable
# above.
CXXFLAGS=

# Additional / custom assembler flags.
#
# NOTE: Includes and defines should use the INCLUDES and DEFINES variable
# above.
ASFLAGS=

# Additional / custom linker flags.
LDFLAGS=

# Additional / custom libraries to link in to the application.
LDLIBS=

# Path to the linker script to use (if empty, use the default linker script).
LINKER_SCRIPT=

# Custom pre-build commands to run.
PREBUILD=

# Custom post-build commands to run.
POSTBUILD=


################################################################################
# Paths
################################################################################

# Relative path to the project directory (default is the Makefile's directory).
#
# This controls where automatic source code discovery looks for code.
CY_APP_PATH=

# Relative path to the shared repo location.
#
# All .mtb files have the format, <URI>#<COMMIT>#<LOCATION>. If the <LOCATION> field
# begins with $$ASSET_REPO$$, then the repo is deposited in the path specified by
# the CY_GETLIBS_SHARED_PATH variable. The default location is one directory level
# above the current app directory.
# This is used with CY_GETLIBS_SHARED_NAME variable, which specifies the directory name.
CY_GETLIBS_SHARED_PATH=../

# Directory name of the shared repo location.
#
CY_GETLIBS_SHARED_NAME=mtb_shared

# Absolute path to the compiler's "bin" directory. The variable name depends on the
# toolchain used for the build. Refer to the ModusToolbox user guide to get the correct
# variable name for the toolchain used in your build.
#
# The default depends on the selected TOOLCHAIN (GCC_ARM uses the ModusToolbox
# software provided compiler by default).
#
# This project's prebuilt Qt for MCUs libraries are compiled with GCC 11.3.1
# (see README.md). Linking them with a newer GCC major version fails with an
# LTO bytecode version mismatch. ModusToolbox otherwise auto-selects the newest
# installed mtb-gcc-arm-eabi toolchain.
#
# The handling below is split into two independent parts so each fix can be
# adopted on its own:
#   PART 1 - selects/pins a compatible GCC 11.x compiler automatically.
#   PART 2 - only informs the user (errors out) when no compatible GCC is found.
# PART 2 is fully self-contained (its own variables) and can be removed entirely
# by deleting everything between the two "inform user" markers without leaving
# any dead variables or affecting PART 1.

# ===== PART 1: select a compatible GCC 11.x compiler ========================
ifeq ($(TOOLCHAIN),GCC_ARM)

# All installed mtb-gcc-arm-eabi versions (user Tools folder, Windows + *nix).
MTB_GCC_VERSIONS := $(notdir $(wildcard \
    $(subst \,/,$(USERPROFILE))/Infineon/Tools/mtb-gcc-arm-eabi/* \
    $(HOME)/Infineon/Tools/mtb-gcc-arm-eabi/*))

# Installed GCC 11.x toolchains (the validated major version).
MTB_GCC_V11 := $(filter 11.%,$(MTB_GCC_VERSIONS))

# When a GCC 11.x is installed, pin to it (prefer 11.3.1) so users do not have
# to rename/remove newer toolchain folders manually.
ifneq ($(MTB_GCC_V11),)
MTB_GCC_PICK := $(if $(filter 11.3.1,$(MTB_GCC_V11)),11.3.1,$(lastword $(sort $(MTB_GCC_V11))))
CY_COMPILER_GCC_ARM_DIR ?= $(firstword $(wildcard \
    $(subst \,/,$(USERPROFILE))/Infineon/Tools/mtb-gcc-arm-eabi/$(MTB_GCC_PICK)/gcc \
    $(HOME)/Infineon/Tools/mtb-gcc-arm-eabi/$(MTB_GCC_PICK)/gcc))
endif

endif # TOOLCHAIN == GCC_ARM (PART 1)

# ===== PART 2: inform the user about an incompatible GCC ====================
#--------------------inform user--------------------------#
# Stop the build with a clear message when only a newer, incompatible GCC (>11)
# is installed and no GCC 11.x is available. Self-contained: delete everything
# between these two markers to opt out; nothing else depends on it.
ifeq ($(TOOLCHAIN),GCC_ARM)
MTB_INFORM_GCC_VERSIONS := $(notdir $(wildcard \
    $(subst \,/,$(USERPROFILE))/Infineon/Tools/mtb-gcc-arm-eabi/* \
    $(HOME)/Infineon/Tools/mtb-gcc-arm-eabi/*))
MTB_INFORM_GCC_V11 := $(filter 11.%,$(MTB_INFORM_GCC_VERSIONS))
MTB_INFORM_GCC_NEWER := $(filter 12.% 13.% 14.% 15.% 16.% 17.% 18.% 19.% 20.%,$(MTB_INFORM_GCC_VERSIONS))
ifeq ($(MTB_INFORM_GCC_V11),)
ifneq ($(MTB_INFORM_GCC_NEWER),)
$(error Incompatible GCC toolchain. Only newer GCC "$(MTB_INFORM_GCC_NEWER)" is \
installed, but this project requires GCC 11.3.1 \
Please install GCC 11.3.1 via the ModusToolbox Setup Program / Early Access \
Pack. See README.md, section "Supported toolchains", for details.)
endif
endif
endif # TOOLCHAIN == GCC_ARM (PART 2)
#--------------------inform user--------------------------#


# Locate ModusToolbox helper tools folders in default installation
# locations for Windows, Linux, and macOS.
CY_WIN_HOME=$(subst \,/,$(USERPROFILE))
CY_TOOLS_PATHS ?= $(wildcard \
    $(CY_WIN_HOME)/ModusToolbox/tools_* \
    $(HOME)/ModusToolbox/tools_* \
    /Applications/ModusToolbox/tools_*)

# If you install ModusToolbox software in a custom location, add the path to its
# "tools_X.Y" folder (where X and Y are the version number of the tools
# folder). Make sure you use forward slashes.
CY_TOOLS_PATHS+=

# Default to the newest installed tools folder, or the users override (if it's
# found).
CY_TOOLS_DIR=$(lastword $(sort $(wildcard $(CY_TOOLS_PATHS))))

ifeq ($(CY_TOOLS_DIR),)
$(error Unable to find any of the available CY_TOOLS_PATHS -- $(CY_TOOLS_PATHS). On Windows, use forward slashes.)
endif

$(info Tools Directory: $(CY_TOOLS_DIR))

# Qt for MCUs project setup:
QUL_DIR ?= $(lastword $(wildcard \
    C:/Qt/QtMCUs/2.* \
    $(HOME)/Qt/QtMCUs/2.*))

ifeq ($(wildcard $(QUL_DIR)),)
$(warning Could not find Qt for MCUs installation. Set the path to the Qt for MCUs SDK using the QUL_DIR environment variable. On Windows, use forward slashes.)
endif
$(info Using Qt for MCUs from $(QUL_DIR). Use the QUL_DIR environment variable to set a different path)

QMLPROJECT_FILE ?= Graphic_SampleDrawing_QDS/Graphic_SampleDrawing.qmlproject
include qt_export.mk

# When Qt for MCUs has not been exported yet, qt_export.mk defines a bootstrap
# target that performs the export and re-invokes make. In that case we must skip
# the includes below: QulExport.mk does not exist yet, and start.mk would start
# a build without the generated sources/include paths.
ifneq ($(wildcard QtMCUs/QulExport.mk),)


## QUL BEGIN ##
# This code was added by qmlprojectexporter.
# Do not touch it because all changes will be lost.
include $(dir $(abspath $(lastword $(MAKEFILE_LIST))))QtMCUs/QulExport.mk
## QUL END ##
include $(CY_TOOLS_DIR)/make/start.mk
endif
