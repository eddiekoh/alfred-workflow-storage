ObjC.import("Foundation")
ObjC.import("AppKit")

const KEYS = [
  "NSURLVolumeNameKey", "NSURLVolumeTotalCapacityKey", "NSURLVolumeAvailableCapacityKey",
  "NSURLVolumeAvailableCapacityForImportantUsageKey", "NSURLVolumeIsInternalKey",
  "NSURLVolumeIsRemovableKey", "NSURLVolumeIsEjectableKey", "NSURLVolumeIsLocalKey",
  "NSURLVolumeLocalizedFormatDescriptionKey"
]

function volumes() {
  const keyObjs = KEYS.map(k => $[k])
  const urls = $.NSFileManager.defaultManager.mountedVolumeURLsIncludingResourceValuesForKeysOptions(
    $(keyObjs), $.NSVolumeEnumerationSkipHiddenVolumes)
  const list = []
  for (let i = 0; i < urls.count; i++) {
    const url = urls.objectAtIndex(i)
    const d = url.resourceValuesForKeysError($(keyObjs), $())
    if (d.isNil()) continue
    const g = key => { try { const v = d.objectForKey($[key]); return v.isNil() ? null : ObjC.unwrap(v) } catch (e) { return null } }
    const total = g("NSURLVolumeTotalCapacityKey") || 0
    if (!total) continue
    const important = g("NSURLVolumeAvailableCapacityForImportantUsageKey") || 0
    const plain = g("NSURLVolumeAvailableCapacityKey") || 0
    const path = ObjC.unwrap(url.path)
    const local = g("NSURLVolumeIsLocalKey") !== false
    const internal = !!g("NSURLVolumeIsInternalKey")
    const ejectable = !!g("NSURLVolumeIsEjectableKey") || !!g("NSURLVolumeIsRemovableKey")
    const free = Math.max(important, plain)
    const kind = path === "/" ? "main" : !local ? "network" : internal && !ejectable ? "internal" : "external"
    list.push({ name: g("NSURLVolumeNameKey") || path, path, total, free, used: Math.max(0, total - free),
      format: g("NSURLVolumeLocalizedFormatDescriptionKey") || "", kind, ejectable })
  }
  const order = { main: 0, internal: 1, external: 2, network: 3 }
  list.sort((a, b) => order[a.kind] - order[b.kind])
  return list
}

function run(argv) {
  const mode = argv[0]
  const list = volumes()
  if (mode === "scan") return JSON.stringify({ ts: Date.now(), volumes: list })
  const v = list[Number(argv[1]) - 1]
  if (!v) return JSON.stringify({})
  if (mode === "open") return JSON.stringify({ open: { type: "file", src: v.path } })
  if (mode === "eject") {
    if (!v.ejectable) return JSON.stringify({ notification: { post: { uid: "storage", title: "Storage", text: `${v.name} can't be ejected` } } })
    const ok = $.NSWorkspace.sharedWorkspace.unmountAndEjectDeviceAtURLError($.NSURL.fileURLWithPath(v.path), $())
    return JSON.stringify(ok ? { sound: { src: "Tink" } } : { notification: { post: { uid: "storage", title: "Storage", text: `Could not eject ${v.name}` } } })
  }
  return JSON.stringify({})
}
