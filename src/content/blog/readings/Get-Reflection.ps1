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
