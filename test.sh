#!/bin/sh
set -eu
cd "$(dirname "$0")"
ritmo_test_dir=$(mktemp -d "${TMPDIR:-/tmp}/ritmo-tests.XXXXXX")
trap 'rm -rf "$ritmo_test_dir"' EXIT
swiftc -swift-version 5 -module-cache-path "$ritmo_test_dir/modules" Ritmo/Models.swift Ritmo/Store.swift Tests/DomainTests.swift -o "$ritmo_test_dir/tests"
"$ritmo_test_dir/tests"
