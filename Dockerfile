# ZeroBounce Dart SDK – test image (Dart 3.14, the stable lane of CI)
# The base is pinned by digest (the multi-arch index of dart:3.14); Dependabot moves it.
FROM dart:3.14@sha256:c2fab5fa611722bc911f4efb2f9d10d2460cd9ce78c47d3a84039833ddd258ef

WORKDIR /app

# Keep the package cache outside root's home, so the test user can read it.
ENV PUB_CACHE=/pub-cache

COPY . .

# Resolve and download the packages at build time, so the tests run without network
# access. The tests run as a non-root user: open the cache to it, and let it write the
# build output that `dart test` keeps in .dart_tool.
RUN dart pub get \
    && chmod -R a+rX /pub-cache \
    && chown -R 65532:65532 /app/.dart_tool

USER 65532:65532

# The test user has no home; the Dart CLI writes its own settings under $HOME.
ENV HOME=/tmp

# Offline tests only; the live suite is opt-in and needs real keys.
CMD ["dart", "test"]
