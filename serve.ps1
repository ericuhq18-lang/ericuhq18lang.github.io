# Static file server — no Node/npm required
$port = 3000
$root = $PSScriptRoot

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

Write-Host "Digital Wallet demo"
Write-Host "Open: http://localhost:$port"
Write-Host "Press Ctrl+C to stop."
Write-Host ""

$mime = @{
    ".html" = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".svg"  = "image/svg+xml"
    ".json" = "application/json"
    ".ico"  = "image/x-icon"
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $path = [Uri]::UnescapeDataString($request.Url.LocalPath)
        if ($path -eq "/" -or $path -eq "") { $path = "/index.html" }
        $file = Join-Path $root ($path.TrimStart("/").Replace("/", "\"))

        if (Test-Path $file -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($file)
            $ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()
            if ($mime.ContainsKey($ext)) {
                $response.ContentType = $mime[$ext]
            }
            $response.StatusCode = 200
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $body = [Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $response.ContentType = "text/plain"
            $response.OutputStream.Write($body, 0, $body.Length)
        }
        $response.Close()
    }
} finally {
    $listener.Stop()
}