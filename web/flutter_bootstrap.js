{{flutter_js}}
{{flutter_build_config}}

// Give each page load a fresh Dart entrypoint URL. This avoids a browser cache
// keeping an older dashboard/data parser after a local web rebuild.
const buildVersion = Date.now();
for (const build of _flutter.buildConfig.builds ?? []) {
  if (!build.mainJsPath) continue;
  const separator = build.mainJsPath.includes('?') ? '&' : '?';
  build.mainJsPath = `${build.mainJsPath}${separator}build=${buildVersion}`;
}

_flutter.loader.load();
