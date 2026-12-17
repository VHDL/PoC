#! /usr/bin/env bash
# ==================================================================================================================== #
# Workarounds for Sphinx's LaTeX builder, adopted from pyTooling/Actions (SphinxDocumentation.yml).                    #
#                                                                                                                      #
# Sphinx names a downloaded image after its URL, not after its MIME type. LaTeX picks the graphics driver by a file's  #
# extension, so a badge like 'raster.shields.io/badge/doc-CC--BY--4.0-green' (saved as 'doc-CC--BY--4.0-green')       #
# fails with "Unknown graphics extension: .0-green".                                                                   #
#                                                                                                                      #
#   Workaround I  - https://github.com/sphinx-doc/sphinx/issues/13190                                                  #
#                   Append the extension matching the file's MIME type, and patch the *.tex files accordingly.         #
#   Workaround II - https://github.com/sphinx-doc/sphinx/issues/13189                                                  #
#                   Replace '%' (from URL encoding) in image file names by '_', and patch the *.tex files.             #
#                                                                                                                      #
# Usage: Sphinx-LaTeX-Images.sh <LaTeX output directory>                                                               #
# Needs: bash, file, find, sed                                                                                         #
# ==================================================================================================================== #
set -u

LaTeXDirectory="${1:?Usage: $0 <LaTeX output directory>}"

printf -- "Changing directory to '%s' ...\n" "${LaTeXDirectory}"
cd "${LaTeXDirectory}" || exit 1

# Patch all *.tex files: replace the LaTeX file reference '{{<old base>}<old ext>}' by '{{<new base>}<new ext>}'.
# Sphinx writes a reference as '{{<name without last extension>}.<extension>}', or '{{<name>}}' for a name without dot.
TeXReference() {
	local fileName="$1"
	if [[ "${fileName}" == *.* ]]; then
		printf -- '{{%s}.%s}' "${fileName%.*}" "${fileName##*.}"
	else
		printf -- '{{%s}}' "${fileName}"
	fi
}

PatchTeXFiles() {
	local oldReference newReference
	oldReference="$(TeXReference "$1")"
	newReference="$(TeXReference "$2")"

	# escape the sed pattern (BRE) and the replacement
	oldReference="$(printf -- '%s' "${oldReference}" | sed -e 's/[]\/$*.^[]/\\&/g')"
	newReference="$(printf -- '%s' "${newReference}" | sed -e 's/[\/&]/\\&/g')"

	sed -i "s/${oldReference}/${newReference}/g" ./*.tex
}

Rename() {
	local oldFile="$1" newFile="$2" indent="$3"

	printf -- "%sRename file to '%s' " "${indent}" "${newFile}"
	if mv "${oldFile}" "${newFile}"; then
		printf -- '[OK]\n'
	else
		printf -- '[FAILED]\n'
		return 1
	fi

	printf -- "%sPatching LaTeX files for '%s' " "${indent}" "${newFile}"
	if PatchTeXFiles "${oldFile}" "${newFile}"; then
		printf -- '[OK]\n'
	else
		printf -- '[FAILED]\n'
		return 1
	fi
}

ExitCode=0

# Workaround I - https://github.com/sphinx-doc/sphinx/issues/13190
MIMETYPE_EXTENSIONS=(
	"image/png:png"
	"image/jpeg:jpg"
	"image/svg+xml:svg"
)

printf -- 'Workaround I: changing file extensions according to the MIME type ...\n'
while IFS=$'\n' read -r file; do
	mime="$(file --mime-type -b "${file}")"
	for entry in "${MIMETYPE_EXTENSIONS[@]}"; do
		mimeType="${entry%%:*}"
		extension="${entry#*:}"

		if [[ "${mime}" == "${mimeType}" ]]; then
			printf -- "  '%s' [%s]\n" "${file}" "${mime}"
			Rename "${file}" "${file}.${extension}" "    " || ExitCode=1
			break
		fi
	done
done < <(find . -maxdepth 1 -type f -not -iname "*.cls" -not -iname "*.sty" -not -iname "*.xdy" -not -iname "*.svg" -not -iname "*.png" -not -iname "*.jpg" -not -iname "*.jpeg" | sed 's:^\./::')

# Workaround II - https://github.com/sphinx-doc/sphinx/issues/13189
printf -- "Workaround II: replacing '%%' in image file names ...\n"
while IFS=$'\n' read -r imageFile; do
	newFile="${imageFile//%/_}"
	if [[ "${imageFile}" != "${newFile}" ]]; then
		printf -- "  '%s'\n" "${imageFile}"
		Rename "${imageFile}" "${newFile}" "    " || ExitCode=1
	fi
done < <(find . -maxdepth 1 -type f \( -iname "*.png" -o -iname "*.svg" -o -iname "*.jpg" -o -iname "*.jpeg" \) | sed 's:^\./::')

exit ${ExitCode}
