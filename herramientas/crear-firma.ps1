# Crea la firma definitiva de la app (D-19). La corre el DUENO, una sola vez.
# La clave queda en Documents\Tienda-firma, fuera de cualquier repo.
$ErrorActionPreference = 'Stop'
$carpeta = Join-Path $env:USERPROFILE 'Documents\Tienda-firma'
$archivo = Join-Path $carpeta 'tienda.jks'
$datos = Join-Path $carpeta 'key.properties'
$keytool = Join-Path $env:USERPROFILE 'dev\jdk-17.0.21.1+2\bin\keytool.exe'
if (Test-Path $archivo) { Write-Host 'La firma ya existe. No se toca nada.' -ForegroundColor Yellow; exit 0 }
if (-not (Test-Path $keytool)) { Write-Host "No encuentro keytool en $keytool" -ForegroundColor Red; exit 1 }

function Read-Clave([string]$texto) {
  $s = Read-Host $texto -AsSecureString
  (New-Object System.Net.NetworkCredential('', $s)).Password
}
Write-Host 'Inventa una contrasena de 8 o mas letras y numeros (sin espacios ni simbolos).'
Write-Host 'No se ve mientras escribes. Anotala en un papel: si se pierde, no se puede actualizar la app.'
$c1 = Read-Clave 'Contrasena'
$c2 = Read-Clave 'Otra vez la misma'
if ($c1 -cne $c2) { Write-Host 'No son iguales. Corre el comando otra vez.' -ForegroundColor Red; exit 1 }
if ($c1 -cnotmatch '^[A-Za-z0-9]{8,}$') { Write-Host 'Tiene que tener 8 o mas letras y numeros, nada mas. Corre el comando otra vez.' -ForegroundColor Red; exit 1 }

New-Item -ItemType Directory -Force $carpeta | Out-Null
$env:TIENDA_CLAVE = $c1
try {
  $ErrorActionPreference = 'Continue'
  & $keytool -genkeypair -storetype PKCS12 -keystore $archivo -alias tienda -keyalg RSA -keysize 2048 -validity 18250 -dname 'CN=Tienda' -storepass:env TIENDA_CLAVE -keypass:env TIENDA_CLAVE
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path $archivo)) { Write-Host 'No se pudo crear la firma.' -ForegroundColor Red; exit 1 }
} finally { Remove-Item Env:\TIENDA_CLAVE -ErrorAction SilentlyContinue }
$lineas = "storePassword=$c1", "keyPassword=$c1", 'keyAlias=tienda', ('storeFile=' + $archivo.Replace('\', '/'))
[IO.File]::WriteAllLines($datos, $lineas)
Write-Host ''
Write-Host 'LISTO. Copia la carpeta Documents\Tienda-firma a un USB.' -ForegroundColor Green
