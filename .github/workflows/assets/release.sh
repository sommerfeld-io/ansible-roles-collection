#!/bin/bash

set -o errexit
set -o pipefail
set -o nounset
# set -o xtrace

VERSION="$1"

## Increment the version numbers in all yaml files, that contain the version number.
## The version inside the yaml files is expected to be in the format: `version: 0.1.0`.
##
## @arg $1 string The version that should be written to the files.
function incrementVersionsInYaml() {
  yaml_files=(
    # "tests/inspec/ansible-baseline/inspec.yml"
  )
  # for file in tests/inspec/*/inspec.yml; do
  #   yaml_files+=("$file")
  # done

  for file in "${yaml_files[@]}"; do
    sed -i "s/version: .*/version: $VERSION/" "$file"
  done
}

## Increment the version numbers of the Omarchy shell plugins in their manifest.json files.
## The version inside the json files is expected to be in the format: `"version": "0.1.0"`.
## The pattern needs the quotes around `version`, so `"schemaVersion"` is left alone.
##
## @arg $1 string The version that should be written to the files.
function incrementVersionsInPluginManifests() {
  for file in omarchy-plugins/files/*/manifest.json; do
    sed -i "s/\"version\": \"[^\"]*\"/\"version\": \"$VERSION\"/" "$file"
  done
}

incrementVersionsInYaml
incrementVersionsInPluginManifests
