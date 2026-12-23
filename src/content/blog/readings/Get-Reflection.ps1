param([string]$GospelPdfPath)

$ErrorActionPreference = 'Stop'

$dateInput = (Read-Host '请输入日期（YYYY-MM-DD）').Trim()
$date = [datetime]::MinValue
$culture = [Globalization.CultureInfo]::InvariantCulture

if (-not [datetime]::TryParseExact($dateInput, 'yyyy-MM-dd', $culture, [Globalization.DateTimeStyles]::None, [ref]$date)) {
    throw '日期无效。请输入有效日期，例如 2026-12-08。'
}

function Get-ArticleParagraphs {
    param(
        [string]$Url,
        [string]$Pattern,
        [string]$SourceName,
        [string]$LineJoin
    )

    $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 30
    $html = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray())
    $article = [regex]::Match($html, $Pattern)
    if (-not $article.Success) {
        throw "找不到${SourceName}正文。请检查网页：$Url"
    }

    $paragraphs = foreach ($paragraph in [regex]::Matches($article.Groups['body'].Value, '(?is)<p\b[^>]*>(?<text>.*?)</p\s*>')) {
        $text = $paragraph.Groups['text'].Value -replace '[\t ]*\r?\n[\t ]*', $LineJoin
        $text = $text -replace '(?i)<br\b[^>]*>', [Environment]::NewLine
        $text = $text -replace '<[^>]+>', ''
        $text = [Net.WebUtility]::HtmlDecode($text).Trim()
        if ($text) { $text }
    }

    if (-not $paragraphs) {
        throw "这一天没有找到可提取的${SourceName}段落。请检查网页：$Url"
    }

    $paragraphs -join ([Environment]::NewLine + [Environment]::NewLine)
}

function Get-GospelOcrLines {
    param([string]$PdfPath, [int]$FirstPage, [int]$LastPage)

    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $null = [Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime]
    $null = [Windows.Data.Pdf.PdfDocument,Windows.Data.Pdf,ContentType=WindowsRuntime]
    $null = [Windows.Storage.Streams.InMemoryRandomAccessStream,Windows.Storage.Streams,ContentType=WindowsRuntime]
    $null = [Windows.Graphics.Imaging.BitmapDecoder,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
    $null = [Windows.Graphics.Imaging.SoftwareBitmap,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
    $null = [Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]
    $null = [Windows.Globalization.Language,Windows.Globalization,ContentType=WindowsRuntime]

    $methods = [System.WindowsRuntimeSystemExtensions].GetMethods() |
        Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
    $asTask = $methods | Where-Object IsGenericMethod | Select-Object -First 1
    $asAction = $methods | Where-Object { -not $_.IsGenericMethod } | Select-Object -First 1
    function Receive-WinRtResult($operation, [type]$resultType) {
        $asTask.MakeGenericMethod($resultType).Invoke($null, @($operation)).GetAwaiter().GetResult()
    }

    $engine = foreach ($tag in 'zh-Hant-TW', 'zh-Hant-HK', 'zh-Hans-CN') {
        $recognizer = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage([Windows.Globalization.Language]::new($tag))
        if ($recognizer) { $recognizer; break }
    }
    if (-not $engine) { throw '请在 Windows 语言设置中安装中文 OCR 功能。' }

    $file = Receive-WinRtResult ([Windows.Storage.StorageFile]::GetFileFromPathAsync($PdfPath)) ([Windows.Storage.StorageFile])
    $pdf = Receive-WinRtResult ([Windows.Data.Pdf.PdfDocument]::LoadFromFileAsync($file)) ([Windows.Data.Pdf.PdfDocument])
    if ($FirstPage -lt 1 -or $LastPage -lt $FirstPage -or $LastPage -gt $pdf.PageCount) {
        throw '引注的页码超出 PDF 范围。'
    }

    for ($number = $FirstPage; $number -le $LastPage; $number++) {
        $page = $pdf.GetPage($number - 1)
        $stream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
        $bitmap = $null
        try {
            $options = New-Object Windows.Data.Pdf.PdfPageRenderOptions
            $options.DestinationWidth = 1700
            $null = $asAction.Invoke($null, @($page.RenderToStreamAsync($stream, $options))).GetAwaiter().GetResult()
            $stream.Seek(0)
            $decoder = Receive-WinRtResult ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
            $bitmap = Receive-WinRtResult ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
            $result = Receive-WinRtResult ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult,Windows.Foundation,ContentType=WindowsRuntime])
            foreach ($line in $result.Lines) {
                [pscustomobject]@{ Page = $number; Text = $line.Text }
            }
        }
        finally {
            if ($bitmap) { $bitmap.Dispose() }
            $stream.Dispose()
            $page.Dispose()
        }
    }
}

function Get-GospelPdfCitations {
    param([string]$Commentary)

    $linkPattern = '\[(?<label>[^\]\r\n]+)\]\((?<url>https://collection\.catholic\.mt/[^\s)#]+\.pdf)#page=(?<page>\d+)\)(?<suffix>[^\[\r\n]*)'
    $pagePattern = '(?:第\s*(?<first>\d+)(?:\s*[-–—]\s*(?<last>\d+))?\s*[页頁]|(?:印刷[页頁]\s*(?:\|\s*)?(?:printed\s+pp?\.\s*)?|printed\s+pp?\.\s*)(?<first>\d+)(?:\s*[-–—]\s*(?<last>\d+))?)'
    foreach ($link in [regex]::Matches($Commentary, $linkPattern)) {
        $url = $link.Groups['url'].Value
        if (-not [uri]::UnescapeDataString($url).EndsWith('/09.福音.pdf')) { continue }

        $firstPage = [int]$link.Groups['page'].Value
        $printed = [regex]::Match($link.Groups['label'].Value, $pagePattern)
        if (-not $printed.Success) {
            $printed = [regex]::Match($link.Groups['suffix'].Value, $pagePattern)
        }
        if (-not $printed.Success) {
            throw "《福音》PDF 第 $firstPage 页的引注缺少印刷页码。"
        }

        $lastPage = $firstPage
        if ($printed.Groups['last'].Success) {
            $lastPage += [int]$printed.Groups['last'].Value - [int]$printed.Groups['first'].Value
        }
        if ($firstPage -lt 1 -or $lastPage -lt $firstPage) {
            throw "《福音》PDF 第 $firstPage 页的引注页码范围无效。"
        }

        [pscustomobject]@{ Url = $url; FirstPage = $firstPage; LastPage = $lastPage }
    }
}

function Get-GospelCommentaryOcr {
    param([datetime]$Date, [string]$LocalPdfPath)

    $relativePath = $Date.ToString("yyyy'/'MM'/'dd", [Globalization.CultureInfo]::InvariantCulture)
    $readingPath = Join-Path $PSScriptRoot "$relativePath/index.mdx"
    if (-not (Test-Path -LiteralPath $readingPath -PathType Leaf)) {
        throw "当天读经文件不存在：$readingPath"
    }

    $reading = Get-Content -LiteralPath $readingPath -Raw -Encoding UTF8
    $commentary = [regex]::Match($reading, '(?ms)^\*\*福音译释摘要 \| Gospel Commentary\*\*\s*(?<body>.*?)^## ')
    $citations = @(Get-GospelPdfCitations -Commentary $commentary.Groups['body'].Value)
    if (-not $citations.Count) { throw '当天译释没有可用的《福音》PDF 页码引注。' }

    if ($LocalPdfPath) {
        $pdfPath = (Resolve-Path -LiteralPath $LocalPdfPath).ProviderPath
    }
    else {
        $pdfPath = Join-Path ([IO.Path]::GetTempPath()) 'ccim-studium-biblicum-gospels.pdf'
        if (-not (Test-Path -LiteralPath $pdfPath -PathType Leaf)) {
            $downloadPath = [IO.Path]::GetTempFileName()
            try {
                Invoke-WebRequest -Uri $citations[0].Url -UseBasicParsing -TimeoutSec 120 -OutFile $downloadPath
                Move-Item -LiteralPath $downloadPath -Destination $pdfPath
            }
            finally {
                if (Test-Path -LiteralPath $downloadPath) { Remove-Item -LiteralPath $downloadPath }
            }
        }
    }

    $lines = @(foreach ($citation in $citations) {
        Get-GospelOcrLines -PdfPath $pdfPath -FirstPage $citation.FirstPage -LastPage $citation.LastPage
    })
    if (-not $lines.Count) { throw '指定页面没有识别到文字。' }

    $pageRanges = ($citations | ForEach-Object { "$($_.FirstPage)–$($_.LastPage)" }) -join '、'
    Write-Host "《福音》PDF 第 $pageRanges 页。请按原书辨认注释的起止行。"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        Write-Host ('{0,3} [PDF {1}] {2}' -f ($i + 1), $lines[$i].Page, $lines[$i].Text)
    }

    $selection = (Read-Host '输入注释起止行（如 20-44），直接回车则仅显示上方整页预览').Trim()
    if (-not $selection) { return }
    if ($selection -notmatch '^(?<first>[1-9]\d{0,5})\s*-\s*(?<last>[1-9]\d{0,5})$') {
        throw '行号格式无效，请输入起止行，例如 20-44。'
    }
    $firstLine = [int]$Matches['first']
    $lastLine = [int]$Matches['last']
    if ($firstLine -gt $lastLine -or $lastLine -gt $lines.Count) { throw '起止行超出预览范围。' }

    $body = $lines[($firstLine - 1)..($lastLine - 1)].Text -join [Environment]::NewLine
    "## 福音译释（OCR 草稿）" + [Environment]::NewLine * 2 + $body
}

$dateParameter = $date.ToString('yyyy-MM-dd', $culture)
$vaticanDate = $date.ToString("yyyy'/'MM'/'dd", $culture)
$sources = @(
    @{
        Url = "https://www.wanyouzhenyuan.cn/index.php?m=daily&stype=thought&date=$dateParameter"
        Pattern = '(?is)<div\b[^>]*\bclass\s*=\s*"article-content"[^>]*>(?<body>.*?)<hr\b[^>]*>'
        SourceName = '反省'
        LineJoin = ''
    }
    @{
        Url = "https://www.vaticannews.va/en/word-of-the-day/$vaticanDate.html"
        Pattern = '(?is)<h2\b[^>]*>\s*The words of the Popes\s*</h2\s*>(?<body>.*?)</section\s*>'
        SourceName = '教宗的话'
        LineJoin = ' '
    }
)

foreach ($source in $sources) {
    try {
        $content = Get-ArticleParagraphs @source
        Write-Output ("## " + $source.SourceName + [Environment]::NewLine * 2 + $content)
    }
    catch {
        Write-Error -ErrorAction Continue -Message ("{0}获取失败。{1} ({2})" -f $source.SourceName, $_.Exception.Message, $source.Url)
    }
}

# 暂停获取福音译释（OCR）。
<#
try {
    Get-GospelCommentaryOcr -Date $date -LocalPdfPath $GospelPdfPath
}
catch {
    Write-Error -ErrorAction Continue -Message ("福音译释获取失败。{0}" -f $_.Exception.Message)
}
#>
