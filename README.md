# Debloat e Diagnóstico — Samsung Galaxy A52s 5G (por ADB, sem root)

Guia, prompt e resultados reais para diagnosticar e limpar um celular Android pelo computador, sem root. O projeto procura sinais de apps abusivos e de rastreamento, explica por que os anúncios "seguem" você mesmo no modo anônimo, mede a saúde da bateria e a pressão de memória, remove o excesso de software de fábrica por ADB e confere o resultado com medidas antes e depois.

Aplicado e documentado aqui em um **Samsung Galaxy A52s 5G (SM-A528B)** com Android 14, One UI 6.1 e Snapdragon 778G, em dezembro de 2026.

> **Créditos:** este repositório foi clonado e adaptado a partir de [**Aka-Weiss/Tirando-defeito-programado-do-celular**](https://github.com/Aka-Weiss/Tirando-defeito-programado-do-celular) (criado por **Weslei Martins** e originalmente testado em um Samsung Galaxy S22), por sua vez inspirado em [cavaleiro-ai/Tirando-defeito-programado-dos-tablets](https://github.com/cavaleiro-ai/Tirando-defeito-programado-dos-tablets). Os arquivos de referência do S22 foram mantidos ao lado dos novos resultados do Galaxy A52s.

## Conteúdo

- [Resultados medidos no Galaxy A52s 5G](#resultados-medidos-no-galaxy-a52s-5g)
- [O que a varredura encontrou no A52s](#o-que-a-varredura-encontrou-no-a52s)
- [Diferenças entre Galaxy A52s (One UI 6.1) e Galaxy S22 (One UI 8.0)](#diferenças-entre-galaxy-a52s-one-ui-61-e-galaxy-s22-one-ui-80)
- [Por que os anúncios seguem você no modo anônimo](#por-que-os-anúncios-seguem-você-no-modo-anônimo)
- [Por que a lista de um tablet não serve para um celular](#por-que-a-lista-de-um-tablet-não-serve-para-um-celular)
- [O que há no repositório](#o-que-há-no-repositório)
- [Requisitos](#requisitos)
- [Passo a passo resumido](#passo-a-passo-resumido)
- [Ajustes que só você faz no celular](#ajustes-que-só-você-faz-no-celular)
- [Usar com um agente de IA](#usar-com-um-agente-de-ia)
- [Problemas comuns](#problemas-comuns)
- [Limites](#limites)
- [Fontes e créditos](#fontes-e-créditos)
- [Licença (MIT)](#licença-mit)

## Resultados medidos no Galaxy A52s 5G

Medidas feitas pelo ADB com o celular em repouso. O "Depois" foi medido 2 minutos após reiniciar.

| Medida | Antes | Depois |
| --- | --- | --- |
| Apps ativos (`--user 0`) | 489 | **449** (-40 pacotes) |
| Espaço livre (`df -h /data`) | 22 GB (79% usado) | **30 GB (73% usado, +7,12 GiB)** |
| `Data-Free` (`dumpsys diskstats`) | 23.584.208 KB (21%) | **31.050.896 KB (27%)** |
| RAM disponível (`MemAvailable`) | 1,56 GiB | **2,24 GiB** (+711 MB) |
| Swap ocupado (RAM Plus) | 2,22 GiB | **1,23 GiB** (-0,99 GiB) |
| Abrir Configurações (3 vezes) | 804 / 347 / 389 ms *(379 / 323 / 310 ms na varredura)* | **454 / 429 / 335 ms** |
| DNS com bloqueio de anúncios | inativo (`opportunistic`) | **ativo e validado (`dns.adguard-dns.com`)** |
| Busca de Wi-Fi e Bluetooth em segundo plano | ligada | **desligada** |

O ganho imediato mais concreto é o **espaço livre (+7,12 GiB / +7,47 GB)**, vindo da limpeza de cache (`pm trim-caches`) e da remoção de pastas órfãs de um app antigo. A RAM livre sobe naturalmente logo depois de reiniciar (e a primeira abertura de apps após o boot tende a ser mais lenta com caches frios), então este projeto não promete percentuais milagrosos de velocidade sem observação no uso diário.

Situação de cada etapa no A52s:

| Parte | Situação | Evidência |
| --- | --- | --- |
| Varredura de segurança e consumo | Funciona | Rodou de ponta a ponta no SM-A528B |
| Remoção de 40 pacotes em 4 grupos | Funciona | Tela inicial respondeu após cada grupo; reiniciou normalmente |
| DNS privado AdGuard | Funciona | Validado em `dumpsys connectivity` e testado com `ping` pós-boot |
| Compilação ART dos apps | Funciona | `cmd package compile -m speed-profile -a` em 147,5 s, sem erro |
| Ligação, SMS, câmera, Quick Share e Android Auto | Teste manual | Devem ser conferidos no uso |
| Redução de anúncios e folga de RAM ao longo dos dias | Observação | Requer alguns dias de uso normal |
| Pasta Segura | Fora do alcance | O ADB não tem acesso ao usuário 150 |

## O que a varredura encontrou no A52s

O sistema estava **original e íntegro**: bootloader travado, inicialização verificada `green`, Knox intacto (`warranty_bit=0`) e nenhum gerenciador corporativo (`Device Owner`). Todos os 78 apps de terceiros vieram da Play Store ou da Galaxy Store, sem proxy, sem VPN e sem leitor de notificações desconhecido. A causa principal da lentidão era **pressão de memória** em um aparelho de 6 GB de RAM:

| Achado | Gravidade | O que foi feito |
| --- | --- | --- |
| **Falta de RAM:** só 1,56 GiB livres e **2,22 GiB em swap** (RAM Plus), com `kswapd0` ativo em repouso | Atenção | Removidos serviços pré-instalados pesados que rodavam sem uso (`smartsuggestions` com 111 MB, `rubin.app` com 61 MB e `dti.samsung` com 31 MB) |
| **Patch de segurança de 15 meses (`2025-09-01`)** | Atenção | Fim de suporte oficial do A52s; redobrada a atenção em permissões e DNS |
| **App de controle de tempo de tela (`StayFree`)** com acessibilidade e sobreposição (124 MB RAM) | Atenção | Reconhecido e mantido pelo dono para avaliar primeiro o ganho das demais mudanças |
| **App de operadora (`com.nvt.cs` — Minha Claro)** com sobreposição e registro de chamadas | Atenção | Identificado antes de remover; app mantido, mas permissão de sobreposição revogada |
| **Opera, Chrome e WhatsApp com permissão para instalar APKs** | Atenção | Permissão `REQUEST_INSTALL_PACKAGES` revogada (`deny`) |
| **DNS privado sem bloqueio** e buscas contínuas de Wi-Fi/BLE ligadas | Atenção | Ativado `dns.adguard-dns.com` (`hostname`) e desligados os scans em 2º plano |
| **Digital Turbine (`com.dti.samsung`), serviços Meta, Microsoft, Bixby Voice, Painéis Edge e 11 vozes TTS estrangeiras** | Atenção | Removidos com `--user 0` após revisão item por item |
| **Bateria com saúde estimada (`mSavedBatteryBsoh`) de 86,1%**, temp. máxima histórica de 50,9 °C e proteção desligada | Informativo | Recomendado ligar a Proteção da bateria nas Configurações |
| **5,75 GB de cache** + 510 MB de pastas órfãs de software já desinstalado (contendo 227 `.jpg` e 1 `.exe`) | Informativo | Cache limpo; conteúdo das pastas listado e apagado somente após confirmação expressa |

## Diferenças entre Galaxy A52s (One UI 6.1) e Galaxy S22 (One UI 8.0)

Comparando com o estudo original feito no Galaxy S22 em [Aka-Weiss/Tirando-defeito-programado-do-celular](https://github.com/Aka-Weiss/Tirando-defeito-programado-do-celular):

1. **Saúde da bateria no `dumpsys battery`:** no A52s, `mSavedBatteryAsoc` apareceu fixo em `100`, enquanto o indicador real veio em `mSavedBatteryBsoh: 86.131` (86,1%).
2. **Pacotes do One UI 6.1 ausentes no One UI 8.0:** pacotes como `com.samsung.android.app.settings.bixby`, `com.samsung.android.app.appsedge` e `com.samsung.android.app.cocktailbarservice` ainda existem e vêm ativos no A52s.
3. **`cocktailbarservice` mantido no One UI 6.1:** além dos painéis laterais, esse serviço participa da **Iluminação Edge** de notificações no One UI 6.1; por segurança, removeram-se apenas os painéis (`appsedge`, `taskedge`, `clipboardedge`, `peoplestripe`) e desligou-se `edge_enable`.
4. **Digital Turbine (`com.dti.samsung`):** presente e ativo em segundo plano na linha Galaxy A, ocupando RAM para sugerir/instalar apps patrocinados.
5. **Reconexão USB pós-boot:** ao rodar `adb reboot`, o One UI 6.1 bloqueia a enumeração de dados USB até que o usuário digite o PIN na tela pela primeira vez.

## Por que os anúncios seguem você no modo anônimo

O modo anônimo apaga histórico e cookies **do aparelho** quando você fecha a aba. Ele não impede:

- **Login na conta Google** ou pesquisa logada dentro da aba anônima.
- **Personalização por conta:** o ID de publicidade do Google e o perfil de personalização do fabricante ligam o uso de apps aos anúncios.
- **Endereço IP:** sites e redes de anúncios reconhecem a sua conexão pelo IP. O DNS com bloqueio reduz rastreadores, mas não esconde o IP (para isso é preciso VPN).
- **SDKs de rastreamento dentro de apps** de compras e redes sociais.
- **Proxy, VPN, certificado de usuário instalado ou app com acessibilidade**, todos verificados durante a varredura.

## Por que a lista de um tablet não serve para um celular

Listas prontas feitas para tablets sem chip ou sem conta Google quebram funções essenciais de um celular de uso diário:

| Pacote | Por que fica no celular |
| --- | --- |
| `com.google.android.apps.messaging` / `com.samsung.android.messaging` | Apps de SMS/RCS |
| `scloud`, `mobileservice`, `spay` | Conta Samsung, backup e Samsung Wallet |
| `knox.attestation`, `knox.app.networkfilter`, `knox.analytics.uploader`, `knox.securefolder` | Bancos, Samsung Wallet, Pass e Pasta Segura dependem do Knox |
| `sharelive`, `aware.service` | Quick Share |
| `projection.gearhead` | Android Auto |
| `forest`, `app.routines` | Bem-estar digital e Modos e Rotinas |
| `daemonapp` | Widget e app de Clima da Samsung |
| `mimage.photoretouching`, `themecenter`, `dressroom` | Editor da Galeria, temas e papéis de parede |
| `game.gos`, `smartfpsadjuster`, `game.gametools` | Controle térmico e recursos durante jogos |

A lista completa do que saiu no A52s está em [`removidos-A52s.txt`](removidos-A52s.txt).

## O que há no repositório

| Caminho | Conteúdo |
| --- | --- |
| `Prompt-celular-diagnostico-e-limpeza.txt` | Prompt completo para um agente de IA diagnosticar e limpar qualquer Android via ADB, com referências do S22 e do A52s |
| `Tutoriais/Passo-a-passo-Galaxy-A52s.md` | Registro técnico detalhado da varredura, diferenças do One UI 6.1 e limpeza do **Galaxy A52s 5G** |
| `removidos-A52s.txt` | Os 40 pacotes removidos do Galaxy A52s 5G, organizados por função, e o que foi mantido |
| `restaurar-A52s.bat` | Script Windows para desfazer as configurações e reinstalar os 40 pacotes do Galaxy A52s 5G |
| `Tutoriais/Passo-a-passo-Galaxy-S22.md` | Estudo de referência original do Galaxy S22 (One UI 8.0), do repositório de origem |
| `removidos-S22.txt` / `restaurar-S22.bat` | Lista e script de restauração de referência do Galaxy S22 |

*(A pasta local `resultados/` e o binário `platform-tools/` ficam no `.gitignore` de propósito para que nenhum identificador de hardware nem lista pessoal de aplicativos seja publicado no Git.)*

## Requisitos

- Celular Android com **Depuração USB** ligada (`Configurações → Sobre o telefone → Informações do software → tocar 7x em Número de compilação`, depois `Configurações → Opções do desenvolvedor → Depuração USB`).
- Computador com o [ADB oficial (Platform-Tools)](https://dl.google.com/android/repository/platform-tools-latest-windows.zip).
- Cabo USB de dados.
- Backup das fotos e conversas em dia antes de qualquer remoção.

## Passo a passo resumido

Detalhes completos em [`Tutoriais/Passo-a-passo-Galaxy-A52s.md`](Tutoriais/Passo-a-passo-Galaxy-A52s.md).

```bash
# Conexão
adb devices -l

# Segurança e integridade (somente leitura)
adb shell getprop ro.build.version.security_patch
adb shell getprop ro.boot.verifiedbootstate        # green = sistema original
adb shell pm list packages -i -3 --user 0           # apps de terceiros e origem
adb shell settings get secure enabled_accessibility_services
adb shell settings get secure enabled_notification_listeners
adb shell appops query-op REQUEST_INSTALL_PACKAGES allow
adb shell dumpsys battery                           # ver mSavedBatteryBsoh / Asoc

# Guardar lista atual e remover pacote apenas do usuário principal
adb shell pm list packages -e --user 0 > antes.txt
adb shell pm uninstall --user 0 NOME.DO.PACOTE

# DNS privado AdGuard + menos rastreio em segundo plano
adb shell settings put global private_dns_specifier dns.adguard-dns.com
adb shell settings put global private_dns_mode hostname
adb shell settings put global wifi_scan_always_enabled 0
adb shell settings put global ble_scan_always_enabled 0

# Animações, cache e compilação ART
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
adb shell pm trim-caches 999G
adb shell cmd package compile -m speed-profile -a

adb reboot
```

**Para reverter:** `adb shell cmd package install-existing NOME.DO.PACOTE`, ou execute [`restaurar-A52s.bat`](restaurar-A52s.bat).

## Ajustes que só você faz no celular

1. **Proteção da bateria:** `Configurações → Bateria → Proteger bateria` (limita a carga máxima para preservar a vida útil).
2. **ID de publicidade:** `Configurações → Google → Todos os serviços → Anúncios → Excluir ID de publicidade`.
3. **Certificados instalados:** `Configurações → Segurança e privacidade → Mais configurações de segurança → Ver certificados de segurança → aba Usuário` (deve estar vazia, salvo certificado digital próprio).
4. **Play Protect:** `Play Store → ícone do perfil → Play Protect → Verificar`.
5. **Conta Google:** revisar e pausar histórico de pesquisas em `myactivity.google.com` se desejar menos personalização de anúncios.

## Usar com um agente de IA

O arquivo [`Prompt-celular-diagnostico-e-limpeza.txt`](Prompt-celular-diagnostico-e-limpeza.txt) instrui um agente com acesso ao terminal a fazer primeiro uma varredura 100% de leitura, apresentar um relatório com causas prováveis e pedir sua aprovação item por item antes de alterar qualquer pacote ou configuração.

## Problemas comuns

| Problema | Solução |
| --- | --- |
| Erro `O token '&&' não é um separador válido` no Windows PowerShell 5.1 | Comandos com `&&` e `%TEMP%` são para `cmd.exe`. No PowerShell 5.1, use `; if ($?) { ... }` e `$env:TEMP`, ou rode `cmd /c "..."` |
| `adb devices` mostra `unauthorized` | Desbloqueie a tela do celular, marque *Sempre permitir neste computador* e toque em **Permitir** |
| Após `adb reboot`, o celular não reconecta ao ADB | Na One UI 6.1, os dados USB ficam bloqueados até o primeiro desbloqueio com PIN após reiniciar. Desbloqueie a tela (e reconecte o cabo se necessário) |
| `Shell does not have permission to access user 150` | É a Pasta Segura. Use sempre `--user 0` nos comandos `pm` |
| Tamanhos por app em `dumpsys diskstats` não mudam na hora | São recalculados diariamente. Compare sempre a linha `Data-Free` |
| Um app removido fez falta | `adb shell cmd package install-existing NOME.DO.PACOTE` |
| Apps removidos voltaram sozinhos | Atualizações de sistema podem reinstalar pacotes de fábrica; basta remover novamente |

## Limites

- **ADB não é antivírus:** ele mostra indícios objetivos, mas não prova que o aparelho está livre de ameaças.
- A Pasta Segura e os dados internos dos apps não podem ser lidos sem root.
- Este projeto não faz root, não desbloqueia bootloader e não altera a ROM original.

## Fontes e créditos

- [**Aka-Weiss/Tirando-defeito-programado-do-celular**](https://github.com/Aka-Weiss/Tirando-defeito-programado-do-celular) — repositório original de **Weslei Martins** (prompt, metodologia e estudo de caso no Galaxy S22) do qual este projeto foi derivado
- [cavaleiro-ai/Tirando-defeito-programado-dos-tablets](https://github.com/cavaleiro-ai/Tirando-defeito-programado-dos-tablets) — inspiração inicial voltada a tablets
- [ADB — documentação oficial do Android](https://developer.android.com/tools/adb)
- [Configuração do ART e filtros de compilação (`speed-profile`)](https://source.android.com/docs/core/runtime/configure)
- [Universal Android Debloater Next Generation](https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation) — base pública de consulta de pacotes
- [AdGuard DNS](https://adguard-dns.io/)

## Licença (MIT)

Distribuído sob a licença [MIT](LICENSE), mantendo o aviso de autoria original de **Weslei Martins** conforme exigido pela licença e licenciando sob os mesmos termos as adaptações para o Galaxy A52s 5G. Você pode usar, copiar, modificar e redistribuir livremente, desde que preserve os avisos de copyright e a licença. Não há garantia: confira cada pacote no seu próprio aparelho antes de remover.
