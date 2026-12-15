$ErrorActionPreference = 'Stop'

$dateInput = (Read-Host '请输入日期（YYYY-MM-DD）').Trim()
$date = [datetime]::MinValue
$culture = [Globalization.CultureInfo]::InvariantCulture

if (-not [datetime]::TryParseExact($dateInput, 'yyyy-MM-dd', $culture, [Globalization.DateTimeStyles]::None, [ref]$date)) {
    throw '日期无效。请输入有效日期，例如 2026-12-08。'
}

$dateParameter = $date.ToString('yyyy-MM-dd', $culture)
$url = "https://www.wanyouzhenyuan.cn/index.php?m=daily&stype=thought&date=$dateParameter"

# Decode the response bytes as UTF-8 before parsing the Chinese text.
$response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30
$html = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray())

# The reflection appears as paragraphs between the article container and its divider.
$article = [regex]::Match($html, '(?is)<div\b[^>]*\bclass\s*=\s*"article-content"[^>]*>(?<body>.*?)<hr\b[^>]*>')
if (-not $article.Success) {
    throw "找不到反省正文。请检查网页：$url"
}

$paragraphs = foreach ($paragraph in [regex]::Matches($article.Groups['body'].Value, '(?is)<p\b[^>]*>(?<text>.*?)</p\s*>')) {
    $text = $paragraph.Groups['text'].Value -replace '\r?\n[\t ]*', ''
    $text = $text -replace '(?i)<br\b[^>]*>', [Environment]::NewLine
    $text = $text -replace '<[^>]+>', ''
    $text = [Net.WebUtility]::HtmlDecode($text).Trim()
    if ($text) { $text }
}

if (-not $paragraphs) {
    throw "这一天没有找到可提取的反省段落。请检查网页：$url"
}

$paragraphs -join ([Environment]::NewLine + [Environment]::NewLine)
