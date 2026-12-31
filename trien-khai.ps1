# Đưa sáu challenge lên Sepolia và Vercel. Chạy lần lượt từng bước:
#   -Buoc tao-vi, trien-khai (hoặc trien-khai-not), xac-minh, dang-nhap-vercel, giao-dien, dia-chi
# Thêm -Bai 3 để chỉ làm một bài. Mật khẩu do bạn tự gõ khi Hardhat hỏi, script không đọc hay lưu.
param(
    [Parameter(Mandatory)][ValidateSet("tao-vi", "xem-vi", "trien-khai", "trien-khai-not", "xac-minh", "dang-nhap-vercel", "giao-dien", "dia-chi")][string]$Buoc,
    [ValidateRange(0, 5)][int[]]$Bai = 0..5
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

function Get-ChallengeDir([int]$So) { (Get-ChildItem $PSScriptRoot -Directory -Filter "challenge-$So-*")[0].FullName }

function Invoke-ProjectYarn([string]$ThuMuc, [string[]]$Lenh) {
    Push-Location $ThuMuc
    try { & node ".yarn/releases/yarn-4.18.1.cjs" @Lenh; $script:MaThoat = $LASTEXITCODE } finally { Pop-Location }
}

function Write-AddressList {
    $dong = @("| Challenge | Contract | Etherscan |", "|---|---|---|")
    foreach ($so in 0..5) {
        $d = Get-ChallengeDir $so
        foreach ($f in Get-ChildItem "$d/packages/hardhat/deployments/sepolia" -Filter *.json -ErrorAction SilentlyContinue) {
            $a = (Get-Content $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).address
            if ($a) { $dong += "| $so | $($f.BaseName) | https://sepolia.etherscan.io/address/$a |" }
        }
    }
    $dong | Out-File "$PSScriptRoot/dia-chi-contract.md" -Encoding utf8
    $dong
}

if ($Buoc -eq "tao-vi") { Invoke-ProjectYarn (Get-ChallengeDir 0) @("generate"); exit $MaThoat }
if ($Buoc -eq "xem-vi") { Invoke-ProjectYarn (Get-ChallengeDir 0) @("account"); exit $MaThoat }
if ($Buoc -eq "dang-nhap-vercel") { Invoke-ProjectYarn (Get-ChallengeDir 0) @("vercel:login"); exit $MaThoat }
if ($Buoc -eq "dia-chi") { Write-AddressList; exit 0 }
if ($Buoc -eq "trien-khai-not") {
    Invoke-ProjectYarn (Get-ChallengeDir 0) @("workspace", "@se-2/hardhat", "exec", "tsx", "$PSScriptRoot/trien-khai-not.mts")
    $ma = $MaThoat; Write-AddressList; exit $ma
}

if ($Buoc -eq "trien-khai") {
    $vi = Read-Host "Địa chỉ ví MetaMask của bạn (0x..., chỉ địa chỉ công khai)"
    if ($vi -notmatch "^0x[0-9a-fA-F]{40}$") { throw "Địa chỉ phải có dạng 0x và 40 ký tự. Tuyệt đối không dán khóa riêng." }
}
if ($Buoc -eq "xac-minh") {
    # Khóa miễn phí, tạo tại https://etherscan.io/myapikey. Gõ ẩn, chỉ giữ trong cửa sổ này.
    $khoa = Read-Host "Khóa API Etherscan của bạn" -AsSecureString
    $env:ETHERSCAN_API_KEY = [Net.NetworkCredential]::new("", $khoa).Password.Trim()
    # Khóa mới tạo có thể cần vài phút mới có hiệu lực
    foreach ($lan in 1..20) {
        $tl = Invoke-RestMethod "https://api.etherscan.io/v2/api?chainid=11155111&module=account&action=balance&address=0x0000000000000000000000000000000000000000&apikey=$env:ETHERSCAN_API_KEY"
        if ($tl.status -eq "1") { Write-Host "Khóa hợp lệ." -ForegroundColor Green; break }
        Write-Host "Lần ${lan}: $($tl.result)"
        if ($lan -eq 20) { throw "Etherscan không nhận khóa này. Kiểm tra lại khóa tại https://etherscan.io/myapikey" }
        Start-Sleep 15
    }
}

$hong = @()
foreach ($so in $Bai) {
    $d = Get-ChallengeDir $so
    Write-Host "`n=== $(Split-Path $d -Leaf) ===" -ForegroundColor Cyan
    switch ($Buoc) {
        "trien-khai" {
            # Lượng ETH thử nghiệm nhỏ để một lần xin faucet là đủ
            [IO.File]::WriteAllText("$d/packages/hardhat/.env", "FRONTEND_ADDRESS=$vi`nDICE_FUND_ETH=0.01`nDEX_INIT_ETH=0.01`n")
            Invoke-ProjectYarn $d @("deploy", "--network", "sepolia", "--skip-prompts")
        }
        "xac-minh" { Invoke-ProjectYarn $d @("verify", "--network", "sepolia") }
        "giao-dien" { Invoke-ProjectYarn $d @("vercel", "--prod", "--yes", "--project", "sre-22120021-$(Split-Path $d -Leaf)") }
    }
    if ($MaThoat -ne 0) { $hong += $so }
}
if ($Buoc -ne "giao-dien") { Write-AddressList }
if ($hong) { Write-Host "`nBài lỗi: $($hong -join ', '). Chạy lại từng bài, ví dụ thêm -Bai $($hong[0])" -ForegroundColor Yellow; exit 1 }
