# Galaxy A52s 5G: diagnóstico, privacidade e limpeza por ADB

Registro completo do diagnóstico e da limpeza feitos em um **Samsung Galaxy A52s 5G (SM-A528B)** em 08/12/2026, seguindo o roteiro e o prompt do projeto original [Aka-Weiss/Tirando-defeito-programado-do-celular](https://github.com/Aka-Weiss/Tirando-defeito-programado-do-celular). Identificadores pessoais (número de série, rede Wi-Fi, IPs e lista individual de apps privados) foram removidos.

## Visão geral

| Item | Valor |
| --- | --- |
| Modelo | Galaxy A52s 5G, SM-A528B (codinome `a52sxq`) |
| Chip | Qualcomm Snapdragon 778G 5G (SM7325, plataforma `lahaina`) |
| Memória e armazenamento | 6 GB de RAM (5,5 GB utilizáveis) e 128 GB internos (106 GB para `/data`) |
| Sistema | Android 14, One UI 6.1, build `UP1A.231005.007.A528BXXSBGYI4` |
| Patch de segurança | `2025-09-01` (15 meses na data da varredura — fim do ciclo de atualizações do modelo) |
| Região | Brasil (CSC `ZTO`) |
| Integridade | Bootloader travado (`flash.locked=1`), verified boot `green`, Knox `warranty_bit=0` |
| Uso | Redes sociais, chip/chamadas/SMS, contas Google e Samsung, Pasta Segura, Modos e Rotinas, Android Auto e bancos |
| Sintoma principal | Lentidão geral no dia a dia após acúmulo gradual de aplicativos |

## Conexão ADB no Windows PowerShell

```powershell
.\platform-tools\adb.exe devices -l
```

- Na primeira tentativa com a Depuração USB recém-ativada, o aparelho apareceu como `unauthorized`. Após marcar *"Sempre permitir a partir deste computador"* e tocar em **Permitir** na tela do celular:

```text
RXXXXXXXXXX  device product:a52sxqxx model:SM_A528B device:a52sxq
```

- **Atenção ao terminal no Windows:** o Windows PowerShell 5.1 não aceita o separador `&&` nem variáveis no formato `%TEMP%` do `cmd.exe` (usa `; if ($?) { ... }` e `$env:TEMP`).

## Varredura (somente leitura)

### Apps e integridade

```bash
adb shell pm list packages -e --user 0
adb shell pm list packages -i -3 --user 0
adb shell dumpsys device_policy
```

- Como o aparelho usa **Pasta Segura** (usuário 150), o parâmetro `--user 0` é obrigatório nos comandos `pm`.
- **489 pacotes ativos**, 33 desativados, 444 de sistema e 78 de terceiros.
- Todos os 78 apps de terceiros vieram das lojas oficiais (`com.android.vending` ou `com.sec.android.app.samsungapps` / `updatecenter`). Nenhum instalador `null` nem APK avulso em `/storage/emulated/0/`.
- Sem `Device Owner`; o único administrador ativo no usuário 0 era o `com.samsung.android.kgclient` (padrão Samsung).

### Poderes perigosos

```bash
adb shell settings get secure enabled_accessibility_services
adb shell settings get secure enabled_notification_listeners
adb shell appops query-op SYSTEM_ALERT_WINDOW allow
adb shell appops query-op REQUEST_INSTALL_PACKAGES allow
```

- **Acessibilidade e sobreposição:** apenas um app de controle de tempo de tela (`StayFree`), reconhecido pelo dono e mantido de propósito para avaliar primeiro o efeito das demais otimizações.
- **Sobreposição + registro de chamadas (`com.nvt.cs`):** o nome técnico do pacote não era óbvio; inspecionando as *activities* com `dumpsys package com.nvt.cs`, confirmou-se ser o app oficial da operadora (**Minha Claro**), que embute um módulo de filtro de spam/menu visual em chamadas. O app foi mantido, revogando-se apenas a permissão `SYSTEM_ALERT_WINDOW`.
- **Leitores de notificação:** apenas componentes de sistema (Android Auto, One UI Home e Smart View).
- **Instalar pacotes (`REQUEST_INSTALL_PACKAGES`):** liberado para Meus Arquivos, Google Drive, Chrome, Opera e WhatsApp.

### Rede

```bash
adb shell settings get global http_proxy            # null
adb shell settings get global private_dns_mode      # opportunistic
adb shell settings get global private_dns_specifier # null
adb shell settings get global wifi_scan_always_enabled # 1
adb shell settings get global ble_scan_always_enabled  # 1
```

Sem proxy nem VPN ativa. O DNS privado estava no padrão `opportunistic` (sem bloqueio de rastreadores/anúncios) e as varreduras contínuas de Wi-Fi e Bluetooth em segundo plano estavam ligadas.

### Bateria (diferença importante no Galaxy A52s / One UI 6.1)

```bash
adb shell dumpsys battery
adb shell dumpsys batterystats --charged
adb shell dumpsys thermalservice
```

Diferente do Galaxy S22 (onde `mSavedBatteryAsoc` mostrava a saúde real), no Galaxy A52s o campo `mSavedBatteryAsoc` veio fixo em `100`, enquanto a estimativa real apareceu em **`mSavedBatteryBsoh`**:

| Campo | Valor | Significado |
| --- | --- | --- |
| `mSavedBatteryBsoh` | `86.131` | Saúde estimada da bateria (BSOH): **86,1%** |
| `mSavedBatteryAsoc` | `100` | Não refletiu o desgaste neste modelo/firmware |
| `mSavedBatteryMaxTemp` | `509` | Temperatura máxima histórica registrada: **50,9 °C** |
| `mProtectBatteryMode` | `0` | Proteção da bateria desligada |
| `temperature` | `303` | Temperatura durante a varredura: 30,3 °C |

### Pressão de memória e armazenamento (causa principal da lentidão)

```bash
adb shell "grep -E 'MemTotal|MemAvailable|SwapTotal|SwapFree' /proc/meminfo"
adb shell dumpsys meminfo
adb shell df -h /data
adb shell dumpsys diskstats
```

- **RAM apertada:** dos 5,25 GiB totais (`5.500.296 kB`), restavam apenas **1,56 GiB disponíveis** (`1.640.692 kB`), com **2,22 GiB empurrados para swap** (RAM Plus de 6 GB) e o processo `kswapd0` ativo mesmo com o aparelho parado.
- Somente três serviços pré-instalados sem utilidade para o dono consumiam **~203 MB de RAM ativa** em repouso:
  - `com.samsung.android.smartsuggestions` (dois processos: 70 MB + 41 MB = **111 MB**)
  - `com.samsung.android.rubin.app` (**61 MB**)
  - `com.dti.samsung` — Digital Turbine (**31 MB**)
- **Armazenamento:** 79% ocupado (84 GB usados de 106 GB; ~22 GB livres), com **5,75 GB em cache de aplicativos**.
- **Sobras de app desinstalado:** foram encontradas duas pastas órfãs (`505 MB` e `5 MB`) de um software de leitura industrial já removido. Antes de apagar, listaram-se as subpastas e extensões (`find ... -type f`), revelando 227 imagens `.jpg` e 1 instalador `.exe` dentro da pasta maior — cumprindo a regra de mostrar o conteúdo e obter confirmação explícita antes de remover arquivos pessoais.

## Diferenças encontradas entre One UI 6.1 (A52s) e One UI 8.0 (S22)

1. Pacotes que já não existiam no One UI 8 do S22 **ainda vêm ativos no One UI 6.1 do A52s**, como `com.samsung.android.app.settings.bixby`, `com.samsung.android.app.appsedge` e `com.samsung.android.app.cocktailbarservice`.
2. O pacote `com.samsung.android.app.cocktailbarservice` foi **mantido de propósito** no One UI 6.1 porque também responde pela Iluminação Edge de notificações; removeram-se apenas os painéis (`appsedge`, `taskedge`, `clipboardedge`, `peoplestripe`) junto com `settings put secure edge_enable 0`.
3. O aparelho trazia **13 pacotes de vozes offline Samsung TTS (`com.samsung.SMT.lang_*`)** ativos. Mantiveram-se Português-BR e Inglês (`pt_br`, `en_us`, `en_gb`) e removeram-se 11 idiomas não utilizados.
4. O Digital Turbine (`com.dti.samsung`), comum na linha Galaxy A vendida no Brasil, estava ativo e rodando em segundo plano.

## Aplicação das mudanças

### Remoção em 4 grupos de 10 pacotes

Todos os 40 pacotes aprovados saíram com `pm uninstall --user 0 PACOTE`, verificando-se após cada grupo que a tela inicial (`com.sec.android.app.launcher/.activities.LauncherActivity`) continuava em foco e com o mesmo PID. A lista completa está em [`../removidos-A52s.txt`](../removidos-A52s.txt).

### Rede, permissões, animações, cache e compilação

```bash
# DNS privado AdGuard validado em dumpsys connectivity + teste de ping
adb shell settings put global private_dns_specifier dns.adguard-dns.com
adb shell settings put global private_dns_mode hostname

# Menos varredura em segundo plano e painel Edge desligado
adb shell settings put global wifi_scan_always_enabled 0
adb shell settings put global ble_scan_always_enabled 0
adb shell settings put secure edge_enable 0

# Revogar instalacao de APKs por navegadores/mensageiro e sobreposicao desnecessaria
adb shell appops set com.opera.browser REQUEST_INSTALL_PACKAGES deny
adb shell appops set com.android.chrome REQUEST_INSTALL_PACKAGES deny
adb shell appops set com.whatsapp REQUEST_INSTALL_PACKAGES deny

# Animacoes mais curtas
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5

# Limpeza de cache e compilacao ART (concluida em 147,5 s)
adb shell pm trim-caches 999G
adb shell cmd package compile -m speed-profile -a
adb reboot
```

> **Detalhe no reinício (One UI 6.1):** após `adb reboot`, o Windows não reenumerou a conexão USB enquanto o aparelho permaneceu na tela *"O telefone foi reiniciado — desbloqueie o telefone"*. Assim que o PIN foi digitado pela primeira vez (e o cabo reconectado), o `adb wait-for-device` prosseguiu normalmente.

## Resultados medidos (2 minutos após o boot, em repouso)

| Medida | Antes | Depois |
| --- | --- | --- |
| Apps ativos (`--user 0`) | 489 | **449** (-40) |
| Espaço livre (`df -h /data`) | 22 GB (79% usado) | **30 GB (73% usado)** |
| `Data-Free` (`diskstats`) | 23.584.208 KB (21%) | **31.050.896 KB (27%, +7,12 GiB)** |
| RAM disponível (`MemAvailable`) | 1,56 GiB | **2,24 GiB** (+711 MB) |
| Swap ocupado (RAM Plus) | 2,22 GiB | **1,23 GiB** (-0,99 GiB) |
| Abrir Configurações (3x) | 804 / 347 / 389 ms *(379 / 323 / 310 ms na varredura)* | **454 / 429 / 335 ms** |
| DNS AdGuard e ajustes | Inativo / padrão | **Ativo, validado e persistente após boot** |

*(Observação: parte do aumento de RAM livre e da redução de swap logo após reiniciar é efeito natural do boot, assim como a primeira abertura de apps tende a ser mais lenta com caches frios.)*
