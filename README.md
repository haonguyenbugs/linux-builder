# Ubuntu Auto Build Tool

**Ubuntu**: (ubuntu-builder.ps1)[ubuntu-builder.ps1]

## Mục tiêu
- Tải **Ubuntu 24.04.3 ISO** vào ổ **D:**
- Shrink ổ **D:** và tạo:
  - **7GB FAT32** → `UBUNTU (E:)`
  - **30GB NTFS** → `UBUNTU_DATA`
- Tải **Universal USB Installer**
- Pop-up để người dùng tự tạo USB boot
- Hướng dẫn cài Ubuntu

---

## Yêu cầu
- Windows 10/11
- Chạy **PowerShell với quyền Administrator**
- Ổ **D:** còn trống tối thiểu **37GB liên tục**

---

## Cách chạy

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\UbuntuAutoBuild.ps1
```

---

## Flow hoạt động
1. Tải ISO Ubuntu vào ổ D:
2. Shrink ổ D:
3. Tạo phân vùng UBUNTU (E:) và UBUNTU_DATA
4. Mở Universal USB Installer
5. User tự tạo USB boot
6. DONE

---

## Sau khi hoàn tất
1. Reboot
2. Vào Boot Menu
3. Chọn Ubuntu và cài đặt