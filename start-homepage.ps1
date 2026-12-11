$ErrorActionPreference = "Stop"
$site = Join-Path $env:USERPROFILE "Desktop\홈페이지"
$port = 8090
$url = "http://127.0.0.1:$port/"

if (-not (Test-Path -LiteralPath $site)) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("홈페이지 폴더를 찾을 수 없습니다.`n$site", "홈페이지 실행")
    exit 1
}

function Test-SiteReady {
    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 2
        return $response.StatusCode -eq 200
    } catch {
        return $false
    }
}

if (-not (Test-SiteReady)) {
    $python = $null
    foreach ($name in @("py", "python")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { $python = $cmd.Source; break }
    }
    if (-not $python) {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("Python이 설치되어 있지 않아 홈페이지를 열 수 없습니다.", "홈페이지 실행")
        exit 1
    }
    if ((Split-Path $python -Leaf) -eq "py.exe") {
        Start-Process -FilePath $python -ArgumentList "-3","-m","http.server","$port" -WorkingDirectory $site -WindowStyle Minimized
    } else {
        Start-Process -FilePath $python -ArgumentList "-m","http.server","$port" -WorkingDirectory $site -WindowStyle Minimized
    }
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 300
        if (Test-SiteReady) { break }
    }
}

Start-Process $url
