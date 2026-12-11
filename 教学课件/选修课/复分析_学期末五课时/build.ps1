[CmdletBinding()]
param(
    [ValidateRange(0, 5)]
    [int[]] $Lesson = @(1, 2, 3, 4, 5, 0)
)

$ErrorActionPreference = 'Stop'
$deckNames = @{
    0 = '教师参考'
    1 = '01-复指数续讲_扩充版'
    2 = '02-指数方程'
    3 = '03-圆反演取像'
    4 = '04-两圆求交'
    5 = '05-同一直线的两种像'
}

Push-Location -LiteralPath $PSScriptRoot
try {
    New-Item -ItemType Directory -Path 'build', '课件' -Force | Out-Null
    foreach ($number in $Lesson) {
        $buildName = "lesson-$number"
        $texInput = "\def\LessonNumber{$number}\input{main.tex}"
        foreach ($pass in 1, 2) {
            & xelatex -interaction=nonstopmode -halt-on-error "-output-directory=build" "-jobname=$buildName" $texInput |
                Out-File -FilePath "build/$buildName-pass$pass.txt" -Encoding utf8
            if ($LASTEXITCODE -ne 0) {
                Get-Content -LiteralPath "build/$buildName-pass$pass.txt" -Tail 35
                throw "XeLaTeX failed. See build/$buildName.log."
            }
        }

        $output = "课件/$($deckNames[$number]).pdf"
        Copy-Item -LiteralPath "build/$buildName.pdf" -Destination $output
        Write-Output $output
    }
}
finally {
    Pop-Location
}
