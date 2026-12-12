# preToolUse: bloquea ediciones cuyo path caiga bajo test/dinero/
$raw = [Console]::In.ReadToEnd()
if (-not $raw) { $raw = '{}' }
try { $in = $raw | ConvertFrom-Json } catch {
  Write-Output '{"permission":"deny","user_message":"Hook block-test-dinero: JSON invalido"}'
  exit 0
}
$paths = @()
if ($in.tool_input) {
  if ($in.tool_input.path) { $paths += [string]$in.tool_input.path }
  if ($in.tool_input.file_path) { $paths += [string]$in.tool_input.file_path }
}
$needle = 'test' + '/' + 'dinero'
foreach ($p in $paths) {
  $norm = ($p -replace '\\', '/').ToLowerInvariant()
  if ($norm -match '(^|/)test/dinero(/|$)') {
    Write-Output (@{
      permission = 'deny'
      user_message = 'Bloqueado: carpeta de tests de dinero (Claude).'
      agent_message = 'No edites esa carpeta; anota en STATE.md.'
    } | ConvertTo-Json -Compress)
    exit 0
  }
}
Write-Output '{"permission":"allow"}'
exit 0
