# Run in PowerShell with XeLaTeX on PATH. All temporary files stay in build/.
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    New-Item -ItemType Directory -Force -Path 'build' | Out-Null
    $outputs = [ordered]@{
        main = '两角和与差的余弦公式_课堂放映.pdf'
        teacher = '两角和与差的余弦公式_教师参考.pdf'
    }
    foreach ($name in $outputs.Keys) {
        foreach ($pass in 1..2) {
            xelatex -interaction=nonstopmode -halt-on-error -output-directory=build "$name.tex"
            if ($LASTEXITCODE -ne 0) { throw "XeLaTeX failed. See build/$name.log" }
        }
        $issues = '^(Overfull|Missing character:|!)|undefined references|has been referenced but does not exist'
        if (Select-String -LiteralPath "build/$name.log" -Pattern $issues -Quiet) {
            throw "Check layout, links and glyphs in build/$name.log"
        }
    }
    foreach ($name in $outputs.Keys) {
        Copy-Item -LiteralPath "build/$name.pdf" -Destination $outputs[$name] -Force
    }
} finally {
    Pop-Location
}
