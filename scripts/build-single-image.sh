#!/bin/bash
set -eo pipefail

if [[ -z $1 ]]; then
    cd "$(dirname "$0")/.."
    yarn build:apps

    docker build \
    -f hosting/single/Dockerfile \
    -t budibase:latest \
    --build-arg BUDIBASE_VERSION=0.0.0+local \
    --build-arg TARGETBUILD=single \
    .
else
    # version = the first argument that is not the --my mode flag
    version=""
    for arg in "$@"; do
        if [ "$arg" != "--my" ] && [[ -z "$version" ]]; then
            version=$arg
        fi
    done

    if [[ -z "$version" ]]; then
        echo "Version is required: $0 --my <version>"
        exit 1
    fi

    if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([+-][0-9A-Za-z.-]+)?$ ]]; then
        echo "Invalid version '$version': expected semver like 4.3.1"
        exit 1
    fi

    cd "$(dirname "$0")/.."

    # write the passed version into lerna.json (source of truth for the image tag)
    node -e '
        const fs = require("fs")
        const lernaFile = "lerna.json"
        const lerna = JSON.parse(fs.readFileSync(lernaFile, "utf8"))
        lerna.version = process.argv[1]
        fs.writeFileSync(lernaFile, JSON.stringify(lerna, null, 2) + "\n")
    ' "$version"
    echo "lerna.json version set to $version"

    yarn run clear

    yarn install --cache-folder /tmp/.yarn-cache
    yarn build:apps

    if [ -f ./crack.js ]; then
        node ./crack.js
    fi

    docker build -f hosting/single/Dockerfile -t akrasnov87/budibase:$version --build-arg BUDIBASE_VERSION=$version --build-arg TARGETBUILD=single .
    size=$(docker image inspect akrasnov87/budibase:$version --format='{{.Size}}' | numfmt --to=iec)
    echo "build finished akrasnov87/budibase:$version (size: $size)"
fi
