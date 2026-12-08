ARG WODBY_BASE_IMAGE
FROM ${WODBY_BASE_IMAGE} AS build

# Node.js builds the frontend assets only; the final image doesn't have it.
USER root
RUN apk add --no-cache nodejs npm
USER wodby

ARG COPY_FROM
COPY --chown=wodby:wodby ${COPY_FROM} /usr/src/app

# Vite writes the assets to public/build. Migrations are compiled into the binary. The project
# must build exactly one binary, or name one with default-run in Cargo.toml.
RUN set -e; \
    if [ ! -f Cargo.toml ]; then echo 'Cargo.toml is missing: build the repository root of a Laravel Rust application' >&2; exit 1; fi; \
    if [ ! -f Cargo.lock ]; then echo 'Commit Cargo.lock: the build uses it with --locked' >&2; exit 1; fi; \
    if [ -f package.json ]; then \
      if [ -f package-lock.json ]; then npm ci; else npm install; fi; \
      npm run build; \
    fi; \
    export CARGO_BUILD_BUILD_DIR=/tmp/cargo-build CARGO_TARGET_DIR=/tmp/cargo-target; \
    cargo build --release --locked --message-format=json-render-diagnostics > /tmp/build.json; \
    binaries=$(jq -r 'select(.reason == "compiler-artifact" and .executable != null and (.target.kind | index("bin"))) | "\(.target.name)\t\(.executable)"' /tmp/build.json | sort -u); \
    if [ "$(printf '%s\n' "${binaries}" | grep -c .)" -gt 1 ]; then \
      default=$(cargo metadata --no-deps --format-version 1 --locked | jq -r --arg manifest "$(pwd -P)/Cargo.toml" '.packages[] | select(.manifest_path == $manifest) | .default_run // empty'); \
      binaries=$(printf '%s\n' "${binaries}" | awk -F '\t' -v name="${default}" '$1 == name'); \
    fi; \
    if [ "$(printf '%s\n' "${binaries}" | grep -c .)" -ne 1 ]; then \
      echo 'Build exactly one binary: set default-run in Cargo.toml' >&2; \
      exit 1; \
    fi; \
    install -m 0755 "$(printf '%s\n' "${binaries}" | cut -f 2)" /tmp/app; \
    mkdir -p public resources/views storage

FROM ${WODBY_BASE_IMAGE}

# The binary runs from /usr/src/app, next to the directories it reads at runtime.
COPY --from=build /tmp/app /home/wodby/.cargo/bin/app
COPY --from=build --chown=wodby:wodby /usr/src/app/public /usr/src/app/public
COPY --from=build --chown=wodby:wodby /usr/src/app/resources/views /usr/src/app/resources/views
COPY --from=build --chown=wodby:wodby /usr/src/app/storage /usr/src/app/storage

CMD ["app"]
