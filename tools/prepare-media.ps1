param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ffmpeg = (Get-Command ffmpeg -ErrorAction Stop).Source
$repoRoot = (Resolve-Path $RepoRoot).Path
$sourceDir = Join-Path $repoRoot "videos"
$videoOutDir = Join-Path $repoRoot "static/videos"
$imageOutDir = Join-Path $repoRoot "static/images"

New-Item -ItemType Directory -Force $videoOutDir, $imageOutDir | Out-Null

function Invoke-Ffmpeg {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    & $ffmpeg @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg failed: $($Arguments -join ' ')"
    }
}

function Resolve-SourceVideo {
    param(
        [Parameter(Mandatory = $true)]
        [string]$BaseName
    )

    $preferred = Join-Path $sourceDir "$BaseName.mp4"
    if (Test-Path $preferred) {
        return $preferred
    }

    $fallback = Join-Path $sourceDir "$BaseName-web.mp4"
    if (Test-Path $fallback) {
        return $fallback
    }

    throw "Missing source video for $BaseName under $sourceDir"
}

$videoSpecs = @(
    @{
        BaseName = "fruit-label"
        OutputVideo = "fruit-label-web.mp4"
        Poster = "fruit-label-poster.jpg"
        PosterTime = "00:00:01.20"
        Frames = @(
            @{ Time = "00:00:01.20"; Output = "carousel1.jpg" }
            @{ Time = "00:00:02.40"; Output = "carousel2.jpg" }
        )
    }
    @{
        BaseName = "gel-label"
        OutputVideo = "gel-label-web.mp4"
        Poster = "gel-label-poster.jpg"
        PosterTime = "00:00:00.90"
        Frames = @(
            @{ Time = "00:00:00.90"; Output = "carousel3.jpg" }
            @{ Time = "00:00:02.10"; Output = "carousel4.jpg" }
        )
    }
)

foreach ($spec in $videoSpecs) {
    $sourceVideo = Resolve-SourceVideo -BaseName $spec.BaseName
    $outputVideo = Join-Path $videoOutDir $spec.OutputVideo
    $posterPath = Join-Path $imageOutDir $spec.Poster

    Invoke-Ffmpeg -Arguments @(
        "-y",
        "-i", $sourceVideo,
        "-vf", "scale='min(1280,iw)':-2",
        "-c:v", "libx264",
        "-preset", "medium",
        "-crf", "23",
        "-pix_fmt", "yuv420p",
        "-movflags", "+faststart",
        "-c:a", "aac",
        "-b:a", "128k",
        $outputVideo
    )

    Invoke-Ffmpeg -Arguments @(
        "-y",
        "-ss", $spec.PosterTime,
        "-i", $outputVideo,
        "-frames:v", "1",
        "-q:v", "2",
        $posterPath
    )

    foreach ($frame in $spec.Frames) {
        Invoke-Ffmpeg -Arguments @(
            "-y",
            "-ss", $frame.Time,
            "-i", $outputVideo,
            "-frames:v", "1",
            "-q:v", "2",
            (Join-Path $imageOutDir $frame.Output)
        )
    }
}

$socialPreview = Join-Path $imageOutDir "social_preview.png"
Invoke-Ffmpeg -Arguments @(
    "-y",
    "-i", (Join-Path $imageOutDir "carousel1.jpg"),
    "-i", (Join-Path $imageOutDir "carousel2.jpg"),
    "-i", (Join-Path $imageOutDir "carousel3.jpg"),
    "-i", (Join-Path $imageOutDir "carousel4.jpg"),
    "-filter_complex", "[0:v]scale=600:315[tl];[1:v]scale=600:315[tr];[2:v]scale=600:315[bl];[3:v]scale=600:315[br];[tl][tr][bl][br]xstack=inputs=4:layout=0_0|600_0|0_315|600_315",
    "-frames:v", "1",
    $socialPreview
)

Invoke-Ffmpeg -Arguments @(
    "-y",
    "-i", (Join-Path $imageOutDir "fruit-label-poster.jpg"),
    "-vf", "scale=64:64:force_original_aspect_ratio=increase,crop=64:64",
    (Join-Path $imageOutDir "favicon.ico")
)
