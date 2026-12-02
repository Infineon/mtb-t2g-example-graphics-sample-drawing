## This file adds a target to perform the initial Qt for MCUs export
QUL_TOOL ?= $(wildcard $(QUL_DIR)/bin/qmlprojectexporter*)
ifeq ($(QUL_TOOL),)
$(error Could not find qmlprojectexporter tool. Use the QUL_DIR variable to point to a Qt for MCUs installation. On Windows, use forward slashes.)
endif
QUL_BOARD_DEFAULTS ?= $(QUL_DIR)/platform/boards/cypress/tviic2d6mlite-baremetal/cmake/BoardDefaults_32bpp_default.qmlprojectconfig

# Command used to perform the Qt for MCUs export.
QUL_EXPORT_CMD = $(QUL_TOOL) $(QMLPROJECT_FILE) \
	  --extend-project Makefile \
	  --project-type modustoolbox \
	  --boarddefaults $(QUL_BOARD_DEFAULTS) \
	  --platform tviic2d6mlite-baremetal \
	  --toolchain gnu \
	  --infineon-resource-generator=tool/graphics/bin/windows/ResourceGenerator.exe \
	  --generate-entrypoint

.PHONY: export_qmlproject
export_qmlproject:
	$(info Exporting $(QMLPROJECT_FILE) into the project)
	$(QUL_EXPORT_CMD)

ifeq ($(wildcard QtMCUs/QulExport.mk),)
# Qt for MCUs has not been exported into this project yet.
#
# The export must NOT run at parse time: the exporter rewrites the Makefile on
# disk while make is still reading it, which corrupts the in-progress parse
# (e.g. "missing separator"). A PREBUILD step runs too late instead: by then
# make has already parsed the Makefile without the generated include paths, so
# the first build fails with errors like "platforminterface/log.h: No such file".
#
# Solution: run the export in a recipe (execution phase, after all parsing is
# done), then re-invoke make so a clean second pass reads QtMCUs/QulExport.mk
# and the generated sources. This makes a single 'make build' work from a clean
# checkout. The Makefile only needs to skip including QulExport.mk / start.mk
# while this bootstrap is pending (see the guard around those includes).
_QUL_GOALS := $(if $(MAKECMDGOALS),$(MAKECMDGOALS),build)
_QUL_BUILD_GOALS := $(filter-out export_qmlproject,$(_QUL_GOALS))

ifneq ($(_QUL_BUILD_GOALS),)
.DEFAULT_GOAL := $(firstword $(_QUL_BUILD_GOALS))
.PHONY: _qul_bootstrap
_qul_bootstrap:
	$(QUL_EXPORT_CMD)
	$(MAKE) $(_QUL_BUILD_GOALS)
$(_QUL_BUILD_GOALS): _qul_bootstrap
	@true
endif
endif

