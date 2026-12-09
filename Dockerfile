# Jorge — two-stage build on Alpine.
#   docker build -t jorge .
#   docker run --rm -p 8080:8080 jorge
#
# Uses Alpine's LuaJIT 2.1 instead of the bundled LuaJIT 2.0.3: 2.0.3 only targets
# x86, and under x86 emulation (e.g. Docker on Apple Silicon) it can't allocate its
# heap in the low 2GB, so luaL_newstate() returns NULL and Jorge segfaults.
# 2.1 runs natively on both amd64 and arm64.

# ---- Build stage: compiler + cmake, discarded after the build ----
FROM alpine:3.21 AS build
RUN apk add --no-cache build-base cmake pkgconf luajit-dev

WORKDIR /src
COPY . .

# The project declares cmake_minimum_required(2.8); CMake 4 needs the policy override.
RUN cmake -S . -B /build -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
      -DJORGE_SYSTEM_LUAJIT=ON -DBUILD_SHARED_LIBS=OFF \
 && cmake --build /build -j"$(nproc)" --target Jorge

# ---- Runtime stage: just the binary, its two shared libs, and the Lua scripts ----
FROM alpine:3.21
RUN apk add --no-cache libstdc++ luajit

# Jorge reads jorgeScripts/ and creates jorge.db relative to its working dir.
WORKDIR /app
COPY --from=build /build/Jorge /usr/local/bin/Jorge
COPY jorgeScripts/ ./jorgeScripts/

EXPOSE 8080
CMD ["Jorge"]
