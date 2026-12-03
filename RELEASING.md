# Releasing LWBGT.jl

1. Set the release version and dependency bounds in `Project.toml`. If the
   minimum `lwbgt_jll` version changes, confirm the new JLL is in General and
   rerun CI against the published artifacts. Merge the release PR and verify CI
   on the resulting `main` commit.
2. On that commit, comment `@JuliaRegistrator register` followed by a
   `Release notes:` section. For a breaking release, use a `## Breaking changes`
   heading and explain the compatibility changes and how to upgrade.
   [Registrator instructions](https://github.com/JuliaRegistries/Registrator.jl#release-notes)
3. Check the generated General PR. If the version intentionally skips a
   sequential increment, such as `0.1.0` to `1.3.0` to match the native release,
   post `[merge approved] [noblock]` on the General PR from the same GitHub
   account that triggered Registrator. Verify that the author-approval label
   appears and the registry checks pass.
   [AutoMerge guidelines](https://juliaregistries.github.io/RegistryCI.jl/stable/guidelines/)
   [General comment handling](https://github.com/JuliaRegistries/General#auto-merge-is-blocked-by-one-of-my-comments-how-do-i-unblock-it)
4. After General merges, verify that TagBot publishes the GitHub release and
   that the tag points to the registered commit. Confirm the version can be
   installed from General in a fresh Julia environment.
   [TagBot instructions](https://github.com/JuliaRegistries/TagBot)
