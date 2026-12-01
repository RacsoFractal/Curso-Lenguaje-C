# ==============================================================================
# Makefile — Curso-Lenguaje-C
# ==============================================================================
# Uso rápido:
#   make                                   compila MAIN (y llama a tu hook)
#   make basic/docs/material_apoyo/02_Lenguaje-C.tex     compila SOLO ese documento
#   make all                               compila todos los documentos
#   make basic                             compila un solo curso
#   make rawlog                            abre el .log crudo de MAIN en less
#   make clean                             limpia los restos de MAIN
#   make clean-all                         limpia build/, products/ y reports/
#   make MAIN=basic/docs/info_curso/3_Proyecto.tex <target>   apunta a otro documento
#
# Hooks personales (archivo `local`, NO se versiona):
#   `local` en la raíz contiene el nombre de TU hook (p. ej. `fractal`). Si
#   existe, make lo llama después de cada compilación —también cuando falla—
#   para tus tareas personales (informe, notificación, visor). Cada quien
#   define su bloque de hook al final de este archivo y lo registra en HOOKS.
#   Sin `local`, solo corre el flujo compartido: .tex -> .pdf, ni informes ni
#   visores (eso es trabajo de cada hook).
# ==============================================================================

MAIN ?= basic/docs/material_apoyo/00_Template.tex
# MAIN puede escribirse con o sin extensión .tex: si no la tiene, se agrega
ifeq ($(suffix $(MAIN)),)
	override MAIN := $(MAIN).tex
endif

LATEXMK	:= latexmk

BUILD					:= build
PRODUCTS			:= products
REPORTS				:= reports
LATEXMK_FLAGS	:= -pdf -interaction=nonstopmode -file-line-error -outdir=$(BUILD)
# "stem" is standard make jargon for a path with its extension stripped
MAINSTEM	:= $(patsubst %.tex,%,$(MAIN))
SUBMAKE	:= $(MAKE)
# Un curso = una carpeta raíz con la misma estructura interna
COURSES	:= basic intermediate advanced

# El mismo documento tiene tres nombres derivados de su stem de producto
# (ej. basic/material_apoyo/00_Template):
#   PSTEM  = basic/material_apoyo/00_Template	(docs/ eliminado)
#   bname  = basic.00_Template								(nombre en build/)
#   rname  = basic.material_apoyo.00_Template	(nombre en reports/)
#   pstem  = PSTEM para cualquier otra fuente .tex (p. ej. $@ en un atajo)
PSTEM		:= $(subst /docs/,/,$(MAINSTEM))
bname		= $(firstword $(subst /, ,$(1))).$(notdir $(1))
rname		= $(subst /,.,$(1))
pstem		= $(subst /docs/,/,$(patsubst %.tex,%,$(1)))

# ------------------------------------------------------------------------------
# Identidad local y hooks personales
# ------------------------------------------------------------------------------

LOCAL := $(strip $(shell cat local 2>/dev/null))
HOOKS := fractal
ifneq ($(LOCAL),)
  ifeq ($(filter $(LOCAL),$(HOOKS)),)
    $(error 'local' dice '$(LOCAL)', pero ese hook no está definido; hooks registrados: $(HOOKS))
  endif
endif
HOOK_DOC  ?= $(PSTEM)
HOOK_VIEW ?= $(if $(filter all $(COURSES),$(MAKECMDGOALS)),,1)
# HOOK_ONLY=view: solo abre el visor (sin informe ni notificación). Lo piden
# main y el atajo .tex cuando el documento ya estaba compilado.
HOOK_ONLY ?=

SOURCES			:= $(foreach c,$(COURSES),$(wildcard $(c)/docs/*/*.tex))
PSTEMS			:= $(subst /docs/,/,$(patsubst %.tex,%,$(SOURCES)))
PDFS				:= $(patsubst %,$(PRODUCTS)/%.pdf,$(PSTEMS))
course_deps	= $(wildcard config/*.tex $(1)/bibliography/*.bib $(1)/code/*) $(shell find $(1)/media -type f)

.DELETE_ON_ERROR:

define compile_doc
	@mkdir -p $(BUILD) $(@D) $(dir $(REPORTS)/$(call rname,$(1)/$*).txt)
	@status=0; \
	$(LATEXMK) $(LATEXMK_FLAGS) -jobname=$(call bname,$(1)/$*) $< || status=$$?; \
	if [ $$status -eq 0 ]; then cp $(BUILD)/$(call bname,$(1)/$*).pdf $@ || status=$$?; fi; \
	$(if $(LOCAL),$(SUBMAKE) --no-print-directory $(LOCAL) HOOK_DOC=$(1)/$* HOOK_VIEW=$(HOOK_VIEW),:) || true; \
	exit $$status
endef

$(PRODUCTS)/basic/%.pdf: basic/docs/%.tex $(call course_deps,basic)
	$(call compile_doc,basic)

$(PRODUCTS)/intermediate/%.pdf: intermediate/docs/%.tex $(call course_deps,intermediate)
	$(call compile_doc,intermediate)

$(PRODUCTS)/advanced/%.pdf: advanced/docs/%.tex $(call course_deps,advanced)
	$(call compile_doc,advanced)

# MAKECMDGOALS es la lista de objetivos escritos en la línea de comandos
TEX_GOALS := $(filter %.tex,$(MAKECMDGOALS))
ifneq ($(TEX_GOALS),)
.PHONY: $(TEX_GOALS)

# submake to avoid recursion
$(TEX_GOALS):
	@$(MAKE) --no-print-directory $(PRODUCTS)/$(call pstem,$@).pdf
	@$(if $(LOCAL),$(SUBMAKE) --no-print-directory $(LOCAL) HOOK_DOC=$(call pstem,$@) HOOK_VIEW=1 HOOK_ONLY=view,:) || true
endif

# ------------------------------------------------------------------------------
# Objetivos principales
# ------------------------------------------------------------------------------

.DEFAULT_GOAL := main

main: $(PRODUCTS)/$(PSTEM).pdf
	@$(if $(LOCAL),$(SUBMAKE) --no-print-directory $(LOCAL) HOOK_DOC=$(PSTEM) HOOK_VIEW=1 HOOK_ONLY=view,:) || true

all: $(PDFS)

basic:        $(filter $(PRODUCTS)/basic/%,$(PDFS))
intermediate: $(filter $(PRODUCTS)/intermediate/%,$(PDFS))
advanced:     $(filter $(PRODUCTS)/advanced/%,$(PDFS))

rawlog:
	@less $(BUILD)/$(call bname,$(PSTEM)).log

# ------------------------------------------------------------------------------
# Limpieza
# ------------------------------------------------------------------------------

clean: guard-clean
	rm -rf $(BUILD)/$(call bname,$(PSTEM)).* \
		$(REPORTS)/$(call rname,$(PSTEM)).txt \
		$(PRODUCTS)/$(PSTEM).pdf

clean-all: guard-clean
	rm -rf $(BUILD) $(PRODUCTS) $(REPORTS)

guard-clean:
	@for d in "$(BUILD)" "$(PRODUCTS)" "$(REPORTS)"; do \
		case "$$d" in ""|"."|".."|"./"|"/"|docs|docs/*|config*|bibliography*|media*|code*|basic*|intermediate*|advanced*) \
			echo "Ruta inválida para limpiar: '$$d'" >&2; exit 2 ;; \
		esac; \
	done

# ------------------------------------------------------------------------------
# Hooks personales
# ------------------------------------------------------------------------------

fractal:
ifneq ($(HOOK_ONLY),view)
	@mkdir -p $(dir $(REPORTS)/$(call rname,$(HOOK_DOC)).txt)
	@$(HOME)/.config/sh-scripts/latex-compile-notify.sh \
		$(BUILD)/$(call bname,$(HOOK_DOC)).log $(REPORTS)/$(call rname,$(HOOK_DOC)).txt || true
endif
	@if [ -n "$(HOOK_VIEW)" ] && test -f $(PRODUCTS)/$(HOOK_DOC).pdf; then \
		pgrep -xa zathura | grep -q "$(notdir $(PRODUCTS)/$(HOOK_DOC).pdf)" \
		|| setsid -f zathura $(PRODUCTS)/$(HOOK_DOC).pdf >/dev/null 2>&1; \
	fi

.PHONY: main all $(COURSES) rawlog clean clean-all guard-clean $(TEX_GOALS) $(HOOKS)
