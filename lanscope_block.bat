@echo off
setlocal
rem ============================================================
rem 目的：Edge・Chromeで、個人のMicrosoft／GoogleアカウントのWebログインを制限（検証用）
rem 対象：検証用PC（Windows 10/11）／LANSCOPEからの配布・実行用（SYSTEM権限）
rem 更新履歴：2026/12/11 LANSCOPE配布用に調整（pause削除・バックアップ先を固定パスに）
rem ============================================================

rem --- 許可するGoogle Workspaceドメイン（★要確認：レックス様の登録ドメインに合わせる）
set "ALLOWED_DOMAIN=career-adv.jp,rex-adv.co.jp"
set "DOMAIN_PATTERN=.*@(career-adv\.jp|rex-adv\.co\.jp)"

rem --- 切り戻し用に、変更前の設定を固定パスに保存（SYSTEM権限でも確実に残す）
set "BK=C:\ProgramData\ブラウザ制限_バックアップ"
mkdir "%BK%" 2>nul
reg export "HKLM\SOFTWARE\Policies\Microsoft\Edge" "%BK%\Edge.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Policies\Google\Chrome" "%BK%\Chrome.reg" /y >nul 2>&1

rem === (1) Microsoft 個人アカウント（login.live.com）のWebログインをブロック ===
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge\URLBlocklist" /v 100 /t REG_SZ /d "login.live.com" /f
reg add "HKLM\SOFTWARE\Policies\Google\Chrome\URLBlocklist" /v 100 /t REG_SZ /d "login.live.com" /f

rem === (2) Google サービスのサインインを許可ドメインのみに制限 ===
reg add "HKLM\SOFTWARE\Policies\Google\Chrome" /v "RestrictSigninToPattern" /t REG_SZ /d "%DOMAIN_PATTERN%" /f
reg add "HKLM\SOFTWARE\Policies\Google\Chrome" /v "AllowedDomainsForApps" /t REG_SZ /d "%ALLOWED_DOMAIN%" /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "AllowedDomainsForApps" /t REG_SZ /d "%ALLOWED_DOMAIN%" /f

rem --- 実行結果ログを残す（任意）
echo %DATE% %TIME% ブラウザ制限を適用しました > "%BK%\apply_log.txt"

endlocal
exit /b 0
