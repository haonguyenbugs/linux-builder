$ErrorActionPreference="Stop"

$IsoUrl="https://mirror.bizflycloud.vn/ubuntu-releases/24.04.3/ubuntu-24.04.3-desktop-amd64.iso"
$IsoPath="D:\ubuntu-24.04.3-desktop-amd64.iso"

$UbuntuLabel="UBUNTU"
$FatSizeGb=7
$DataSizeGb=30
$TargetLetter="E"
$DataLabel="UBUNTU_DATA"

$UuiUrl="https://universal-usb-installer.vi.uptodown.com/windows/dw/2992441"
$UuiPath=Join-Path $env:TEMP "UniversalUsbInstaller.exe"

$NeedBytes=($FatSizeGb+$DataSizeGb)*1GB

function Get-Exe($Name){
  $c=Get-Command $Name -ErrorAction SilentlyContinue
  if($c){$c.Source}else{$null}
}

function DownloadFile($Url,$Out){
  if(Test-Path $Out){
    $fi=Get-Item $Out
    if($fi.Length -gt 0){Write-Host "Already exists: $Out"; return}
    Remove-Item $Out -Force -ErrorAction SilentlyContinue
  }

  $aria=Get-Exe "aria2c.exe"
  if($aria){
    & $aria "-x16" "-s16" "-k1M" "-c" "-o" ([IO.Path]::GetFileName($Out)) "-d" ([IO.Path]::GetDirectoryName($Out)) $Url
    return
  }

  $curl=Get-Exe "curl.exe"
  if($curl){
    & $curl "-L" "--fail" "--retry" "5" "-C" "-" "-o" $Out $Url
    return
  }

  try{
    Start-BitsTransfer -Source $Url -Destination $Out -ErrorAction Stop
  }catch{
    Invoke-WebRequest -Uri $Url -OutFile $Out -UseBasicParsing
  }
}

if(!(Test-Path "D:\")){throw "D drive not found"}
DownloadFile $IsoUrl $IsoPath

$DPart=Get-Partition -DriveLetter D -ErrorAction Stop
$DiskNumber=$DPart.DiskNumber
$DPartNumber=$DPart.PartitionNumber

$Disk=Get-Disk -Number $DiskNumber
if($Disk.IsReadOnly -or $Disk.IsOffline){throw "Disk $DiskNumber not writable/offline"}

$Supported=Get-PartitionSupportedSize -DiskNumber $DiskNumber -PartitionNumber $DPartNumber
$NewSize=$DPart.Size-$NeedBytes
if($NewSize -lt $Supported.SizeMin){throw "Not enough space to shrink D:. Need $(($NeedBytes/1GB))GB free contiguous."}

Resize-Partition -DiskNumber $DiskNumber -PartitionNumber $DPartNumber -Size $NewSize

$EInUse=Get-Partition -ErrorAction SilentlyContinue | Where-Object {$_.DriveLetter -eq $TargetLetter}
if($EInUse){throw "Drive letter $TargetLetter is already in use. Free it first."}

$FatPart=New-Partition -DiskNumber $DiskNumber -Size ($FatSizeGb*1GB) -DriveLetter $TargetLetter
Format-Volume -Partition $FatPart -FileSystem FAT32 -NewFileSystemLabel $UbuntuLabel -Confirm:$false

$DataPart=New-Partition -DiskNumber $DiskNumber -Size ($DataSizeGb*1GB) -AssignDriveLetter
Format-Volume -Partition $DataPart -FileSystem NTFS -NewFileSystemLabel $DataLabel -Confirm:$false

DownloadFile $UuiUrl $UuiPath
Start-Process -FilePath $UuiPath
Start-Process explorer.exe "/select,`"$IsoPath`""

Add-Type -AssemblyName PresentationFramework
[System.Windows.MessageBox]::Show("Mở Universal USB Installer và tự chọn ISO: $IsoPath + USB để tạo boot Ubuntu. Xong bước này tự làm.","User Step Required","OK","Information") | Out-Null

Write-Host ""
Write-Host "DONE"
Write-Host "1. Reboot"
Write-Host "2. Go to boot menu"
Write-Host "   (usually F12, F11, ESC or DEL key right after power on)"
Write-Host "3. Choose ubuntu and install"