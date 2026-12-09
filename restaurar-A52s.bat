@echo off
rem Desfaz as mudancas reversiveis feitas no Galaxy A52s 5G (SM-A528B).
rem Usa o adb ao lado do script (pasta platform-tools) ou o que estiver no PATH.
set ADB=adb
if exist "%~dp0platform-tools\adb.exe" set ADB="%~dp0platform-tools\adb.exe"

%ADB% shell settings put global private_dns_mode opportunistic
%ADB% shell settings delete global private_dns_specifier
%ADB% shell settings put global wifi_scan_always_enabled 1
%ADB% shell settings put global ble_scan_always_enabled 1
%ADB% shell settings put secure edge_enable 1
%ADB% shell appops set com.opera.browser REQUEST_INSTALL_PACKAGES allow
%ADB% shell appops set com.android.chrome REQUEST_INSTALL_PACKAGES allow
%ADB% shell appops set com.whatsapp REQUEST_INSTALL_PACKAGES allow
%ADB% shell settings put global window_animation_scale 1.0
%ADB% shell settings put global transition_animation_scale 1.0
%ADB% shell settings put global animator_duration_scale 1.0

for %%P in (
  com.facebook.appmanager
  com.facebook.services
  com.facebook.system
  com.dti.samsung
  com.samsung.android.rubin.app
  com.samsung.android.dqagent
  com.sec.android.diagmonagent
  com.samsung.android.ipsgeofence
  com.samsung.android.smartsuggestions
  com.microsoft.appmanager
  com.samsung.android.bixby.agent
  com.samsung.android.bixby.wakeup
  com.samsung.android.app.settings.bixby
  com.samsung.android.app.appsedge
  com.samsung.android.app.taskedge
  com.samsung.android.app.clipboardedge
  com.samsung.android.service.peoplestripe
  com.samsung.android.smartmirroring
  com.samsung.android.allshare.service.mediashare
  com.samsung.android.mdx.kit
  com.samsung.android.app.watchmanagerstub
  com.samsung.android.game.gamehome
  com.google.android.apps.tachyon
  com.samsung.android.kidsinstaller
  com.samsung.android.app.parentalcare
  com.samsung.android.smartswitchassistant
  com.sec.android.easyMover.Agent
  com.samsung.storyservice
  com.samsung.android.widget.pictureframe
  com.samsung.SMT.lang_de_de_f00
  com.samsung.SMT.lang_es_es_f00
  com.samsung.SMT.lang_es_mx_f00
  com.samsung.SMT.lang_es_us_f00
  com.samsung.SMT.lang_fr_fr_f00
  com.samsung.SMT.lang_hi_in_f00
  com.samsung.SMT.lang_it_it_f00
  com.samsung.SMT.lang_pl_pl_f00
  com.samsung.SMT.lang_ru_ru_f00
  com.samsung.SMT.lang_th_th_f00
  com.samsung.SMT.lang_vi_vn_f00
) do %ADB% shell cmd package install-existing %%P

echo Restaurado. Reinicie o celular.
