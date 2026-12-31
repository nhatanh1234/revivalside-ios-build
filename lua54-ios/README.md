# lua54 iOS static lib (team D, 2026-12-29)

Lua 5.4.8 official source from https://www.lua.org/ftp/lua-5.4.8.tar.gz
(SHA-256 `4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae`,
matches lua.org listing). `src/` holds the 32 library `.c` files + headers
(`lua.c`/`luac.c` interpreter/compiler mains excluded). License: MIT, see
header in `src/lua.h`.

Game tables are Lua 5.4 bytecode (header `1B 4C 75 61 54`), loaded through
NKMLua -> NLua/KeraLua -> P/Invoke `lua54`. On iOS the static lib links into
the app binary, so `KeraLua/NativeMethods.cs` uses
`DllImport("__Internal")` under `UNITY_IOS && !UNITY_EDITOR`.

## Build (macOS / GitHub Actions macos runner, before Unity iOS export)

```sh
sh unity-project/lua54-ios/build-lua54-ios.sh
# -> unity-project/project/ExportedProject/Assets/Plugins/iOS/liblua54.a
#    (arm64, iphoneos SDK, min iOS 13, -DLUA_USE_IOS)
```

`liblua54.a.meta` (PluginImporter, iOS only) is already in
`Assets/Plugins/iOS/`; the `.a` itself must be produced on macOS because
the Linux VM has no Apple SDK. The IPA workflow must run the script above
before the Unity/Xcode build, or the link fails on `_lua*` symbols.

## Verified on Linux 2026-12-29 (log logs/lua54-tables-d-20261229.log)

- Native build of all 32 sources + interpreter loads a real table
  `LUA_AD_TEMPLET.luac`: global `AD_TEMPLET`, 1 row, 9 fields
  (IDX=1, RewardItemValue=1000, ...).
- Cross-compile all 32 sources with
  `clang -target arm64-apple-ios15.0 -DLUA_USE_IOS` (shim libc headers,
  compile-check only, archive NOT shipped: shim `jmp_buf`/`FILE` ABI is
  not Darwin's): 32/32 Mach-O arm64 objects; archive defines all
  126/126 `lua*`/`luaL*` symbols P/Invoked by `KeraLua/NativeMethods.cs`.
- Not verified: real Xcode link, Unity import, iPhone run.
