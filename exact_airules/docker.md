# Dockerfiles

- Match the optimization priority to the target. For development Dockerfiles or stages, prefer fast initial and
  incremental builds over image size. For production Dockerfiles or final runtime stages, prefer smaller images over
  build speed. If one Dockerfile contains both targets, apply each priority to its corresponding stage.
- Treat layer-cache behavior as a design requirement. For each `FROM`, `ARG`, `COPY`/`ADD`, and `RUN`, determine what
  can invalidate it and all later layers. Design for a representative small source, config, manifest, lockfile, or build
  argument change to rebuild only work that depends on that input. Never hide a required input to preserve a cache hit.
- Put stable, expensive work before volatile, cheap work. Copy dependency manifests and lockfiles before project source;
  keep the build context and `.dockerignore` narrow; defer broad copies and volatile metadata; use BuildKit cache mounts
  and stage boundaries when supported. Do not combine unrelated work only to reduce layer count when it lowers cache
  reuse.
- By default, prefer genuine upstream prebuilt images, packages, and binaries over source compilation. Confirm the
  publisher and source, pin versions or digests, and use upstream checksums or signatures when available. Compile from
  source only when compatibility, custom patches, project policy, unavailable artifacts, or stronger provenance and
  reproducibility requirements make it necessary.
- For a nontrivial Dockerfile change, inspect cache output and time a representative warm rebuild when practical. Report
  expensive layers that a small unrelated change still invalidates.
