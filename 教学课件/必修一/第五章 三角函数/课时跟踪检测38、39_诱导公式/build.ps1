# Run from PowerShell with XeLaTeX available on PATH.
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    New-Item -ItemType Directory -Force -Path 'build' | Out-Null
    foreach ($name in 'main', 'practice') {
        foreach ($pass in 1..2) {
            xelatex -interaction=nonstopmode -halt-on-error -output-directory=build "$name.tex"
            if ($LASTEXITCODE -ne 0) {
                throw "XeLaTeX pass $pass failed. See build/$name.log"
            }
        }
        if (Select-String -LiteralPath "build/$name.log" -Pattern '^(Overfull|Missing character:|!)' -Quiet) {
            throw "Check layout and glyphs in build/$name.log"
        }
    }
    Copy-Item -LiteralPath 'build/main.pdf' -Destination '课时跟踪检测38、39_逐题讲评.pdf' -Force
    Copy-Item -LiteralPath 'build/practice.pdf' -Destination '课时跟踪检测38、39_课堂练习.pdf' -Force
} finally {
    Pop-Location
}
