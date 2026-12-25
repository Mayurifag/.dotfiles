# Production Builds for My Computers

- In every language, prioritize runtime speed over build time and binary size. Enable the strongest safe speed
  optimizations the toolchain supports, including vectorization and link-time optimization. Use profile-guided
  optimization when you can collect or reuse a representative profile.
- Verify the target CPU and OS support. Enable all available SIMD features, including AVX variants on x86 and NEON
  on Arm. Use `native` only when the build CPU matches the deployment target. Otherwise specify the target explicitly.
- For multiple CPUs, prefer per-target builds or runtime dispatch. Keep shared binaries compatible with every
  supported target. Scope machine-specific flags to the intended release builds.
- Verify effective settings and test the optimized artifact. Preserve correctness and security. Benchmark on the
  target when practical. Use faster measured settings over defaults and report any limits on optimization.
