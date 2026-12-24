# Crashlytics, Analytics, Performance e In-App Messaging

`AppTelemetry` centraliza a integração. A coleta é ativada em release e
desativada em debug/profile por padrão. Para testar ou desativar explicitamente,
use `--dart-define=TELEMETRY_ENABLED=true` ou `false` no build.

## Eventos implementados

Lista completa, com parâmetros e significado: [FIREBASE-METRICAS.md §4](../../FIREBASE-METRICAS.md).
Resumo: `login`, `sign_up`, `onboarding_age_blocked`, `onboarding_completed`,
`workout_started`, `workout_completed`, `workout_load_suggestion_shown`,
`workout_load_suggestion_followed`, `personal_record_achieved`,
`personal_record_celebration_viewed`, `workout_summary_pr_section_viewed`,
`assistant_message_sent`,
`assistant_reply`, `assistant_photo_sent`,
`execution_analysis_opened`, `execution_analysis_consent_declined`,
`execution_analysis_camera_failed`, `execution_analysis_completed`,
`execution_analysis_feedback`, `exercise_swapped`, `video_opened`, `paywall_viewed`,
`paywall_plan_selected`, `paywall_dismissed`, `purchase_started`,
`purchase_pending`, `purchase_cancelled`, `purchase_failed`,
`purchase_completed`, `restore_completed`, `push_opened`,
`update_prompt_dismissed`, `update_store_opened`, `screen_view`.

Os 5 eventos de progressão de carga/PR (ADR 0003, a partir da 3.6.0) nunca levam
`exerciseId`/nome do exercício — convenção do app de só mandar valores fechados
(enums, booleanos, números) para o Analytics.

A rota `/paywall` está na lista de rotas conhecidas (`screen_view`); a origem
(`?source=`) não vai para o nome da tela, só para o parâmetro `source` dos
eventos do paywall.

Parâmetros passam por `AppTelemetry.sanitizeParams` e são sempre valores
fechados (enums, booleanos, números): nunca mensagens, fotos, exercícios, ids ou
dados de saúde. Data de nascimento, idade e CPF nunca são enviados: o app só
calcula no aparelho os booleanos `is_minor` e `allow_personalized_ads`.
Rotas são limitadas a nomes conhecidos, sem queries ou IDs.
O identificador de publicidade está desabilitado.

## Tour e navegação (3.6.13+66)

| Evento | Parâmetros | Quando dispara | O que não comprova |
|---|---|---|---|
| `feature_tour_started` | `source` (`auto` ou `menu`), `steps` (nº de balões) | O tour abriu com pelo menos um balão visível | Que a pessoa leu algum balão |
| `feature_tour_completed` | `source`, `last_step`, `steps` | Tocou em "Concluir" no último balão | — |
| `feature_tour_skipped` | `source`, `last_step`, `steps` | Tocou em "Pular"; `last_step` é o balão em que parou | — |
| `overlay_opened` | `kind` (`sheet`, `dialog`, `other`), `parent_screen` (rota de origem) | Bottom sheet, dialog ou outra rota modal foi aberta | Telas de página: essas o `screen_view` já mede |
| `nav_tab_tapped` | `tab` (`home`, `reports`, `menu`), `blocked` (`true`/`false`) | Toque na barra inferior | Que a navegação aconteceu: com `blocked=true` ela não acontece |
| `assistant_opened` | `source` (`fab`) | Toque no botão do assistente | — |

Os eventos `feature_tour_*` também trazem `tour`, que identifica o tour: `shell`
(Início), `workout_list` (lista do treino do dia) ou `workout_execution` (tela de
execução). `source` é `auto` (primeira vez), `help` (ícone de ajuda) ou `menu`
(item do Menu). `last_step` usa o nome do passo: `home`, `reports`, `menu`,
`assistant`, `execute`, `swap`, `sets`, `timer` ou `weight`.

O tutorial da execução roda na tela de exemplo (`/workout/tutorial/execution`), com
um exercício fictício e sem dados reais. Por isso os eventos com `tour=workout_execution`
vêm dessa tela, e não da execução real. Ao abrir um exercício de força pela primeira
vez, a tela de exemplo abre antes, com `source=auto`.

Valores de `last_step` e `tab` usam o nome de Analytics de cada alvo (`home`, `reports`,
`menu`, `assistant`). `blocked` chega como string `'true'`/`'false'`, porque o
`sanitizeParams` converte booleanos.

Os balões do tour são: Início sempre; Relatórios, Menu e Assistente só para
assinantes (e o Assistente só com a flag `assistant_enabled` ligada). Quem não
assina vê apenas o balão da Início, porque as outras abas estão bloqueadas para
essa pessoa.

### Dimensões personalizadas no GA

Os parâmetros só aparecem em relatórios do GA depois de cadastrados como dimensão
personalizada: **Admin → Definições personalizadas → Criar dimensão personalizada**,
escopo **Evento**, e o nome do parâmetro exatamente como está aqui:

| Nome de exibição sugerido | Parâmetro |
|---|---|
| Tutorial | `tour` |
| Origem do tour | `source` |
| Último balão do tour | `last_step` |
| Balões do tour | `steps` |
| Tipo de overlay | `kind` |
| Tela de origem do overlay | `parent_screen` |
| Aba tocada | `tab` |
| Aba bloqueada | `blocked` |
| Etapa da falha de compra | `stage` |
| Código da falha de compra | `code` |

`stage` e `code` já são enviados por `purchase_failed`, mas nunca foram cadastrados.
Cadastrar agora não traz o histórico anterior: dados enviados antes da criação
normalmente não ficam disponíveis para a dimensão. Para histórico, use o export do
BigQuery.

O limite padrão de dimensões personalizadas de evento por propriedade é de 50.
Confira o uso no painel antes de cadastrar mais.

### Relatórios que esses eventos permitem montar

- **Funil do tour:** `feature_tour_started` → `feature_tour_completed`, com a
  dimensão `source` na quebra. Mostra quantos terminam versus pulam.
- **Interesse em assinar:** `nav_tab_tapped` com `blocked=true`, por aba. Quem
  toca em uma aba bloqueada demonstrou interesse, e isso é um sinal para a
  campanha de conversão.
- **Overlays por tela:** `overlay_opened` por `kind` e `parent_screen`. Revela quais
  telas abrem sheets e dialogs com frequência, por exemplo o vídeo de exercício.
- **Funil de ativação:** em Explorar → Exploração de funil, na ordem `first_open`,
  `sign_up`, `onboarding_completed`, `paywall_viewed`, `purchase_started`,
  `purchase_completed`.

### Validação antes de confiar nos números

1. Gere um build de release com `--dart-define=TELEMETRY_ENABLED=true` e instale
   em um aparelho em modo de depuração do Analytics (DebugView).
2. Dispare: tour completo, tour com "Pular", uma bottom sheet, um toque em aba
   bloqueada e um toque em aba liberada.
3. Confirme no DebugView que cada evento chega com os parâmetros da tabela.

Como a conta de teste do time está no mesmo projeto, as ações de teste aparecem
nos relatórios. Isso é esperado, e não há filtro específico para ele.

## Identidade e segmentos

`UserTelemetrySync` ([user_telemetry_sync.dart](../lib/core/telemetry/user_telemetry_sync.dart))
roda no início do app, no login/logout e após compra:
- `user_id` do Analytics e User ID do Crashlytics = JWT `sub` (UUID interno da
  conta, pseudônimo; nunca telefone/email/CPF). Limpo no logout.
- User properties (espelhadas como custom keys do Crashlytics): `plan`,
  `has_whatsapp_link`, `training_focus`, `internal_tester`,
  `allow_personalized_ads`.
- `plan` (`planOf`): `trial` quando `isFreeTrial || storeTrial != null` — os 7 dias
  grátis da loja contam como trial, não como pago; `paid` só com assinatura válida
  e `storeTrial == null`. `willRenew` não entra na decisão: trial com renovação
  desligada continua `trial` até expirar. Vale também para o tópico FCM
  (`plan_trial` em vez de `plan_paid`). Decisão de produto em
  `docs/product/20261202-plano-analytics-trial-loja.md`.
- Menores de 18 (pela data de nascimento do perfil, calculada no aparelho):
  `setConsent(adPersonalizationSignalsConsentGranted: false)` e
  `allow_personalized_ads=false`. Também é aplicado logo após o cadastro.
- Tópico FCM `plan_<plano>` (apenas um por vez; todos removidos no logout).

Com isso os dados de uso/diagnóstico são **vinculados ao usuário**: o Data safety
da Play e o App Privacy da Apple precisam declarar isso.

## Erros e símbolos

Erros Flutter e assíncronos não tratados são registrados como fatais. Não
fatais: `save_workout`, `cache_workout`, `store_billing_<etapa>_<código>` e, via
`HttpErrorInterceptor`, `http_5xx <MÉTODO> <endpoint>`/`http_timeout …` (no
máximo 1 por endpoint a cada 5 min). Apenas tipo, stack trace e categoria são
enviados: mensagens de exceção podem conter tokens ou conteúdo de requisições e
são omitidas. Texto variável e seguro (ex.: mensagem da loja) vai na custom key
`error_detail`. Também são enviadas as keys `screen` e `workout_active` e uma
trilha de logs (`nav:<tela>`, `http <status> <endpoint>`), sem payload.
Falhas de transmissão de telemetria não interrompem essas operações.

O plugin Gradle Crashlytics integra os símbolos/mapeamento Android ao build.
O workflow beta envia os dSYMs do archive iOS pelo `upload-symbols` do pod,
antes do envio ao TestFlight, e guarda os dSYMs como artifact por 90 dias.
Releases históricas sem Crashlytics pulam o upload. Builds feitos fora do CI
precisam enviar seus próprios dSYMs. Não usamos obfuscação Dart; se adicionada,
também será necessário preservar/enviar os arquivos de `--split-debug-info`.

## Ativação e verificação

1. No projeto Firebase existente, confirme que Google Analytics está habilitado
   em Configurações → Integrações. Não foi alterada configuração remota nesta tarefa.
2. Abra Crashlytics e conclua a configuração do app, se o console solicitar.
3. Publique um novo build e navegue/faça login para validar Analytics.
4. Verifique os eventos em Analytics e relatórios de erros no Crashlytics.
   O processamento não é necessariamente imediato.

Em Android, para DebugView, além de habilitar TELEMETRY_ENABLED no build:

```bash
adb shell setprop debug.firebase.analytics.app com.personalia.personalia_app
```

Para desativar DebugView:

```bash
adb shell setprop debug.firebase.analytics.app .none.
```

Não há botão de crash em produção. Testes locais verificam sanitização de rotas
e execução sem Firebase; a entrega real precisa ser validada em um aparelho.

Referências: [Crashlytics Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-started),
[Analytics Flutter](https://firebase.google.com/docs/analytics/flutter/get-started),
[Símbolos Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-deobfuscated-reports).

## Performance Monitoring

`PerformanceInterceptor` instrumenta as requisições do Dio compartilhado,
medindo duração e status HTTP. Cada requisição tem sua própria métrica,
encerrada em sucesso ou erro, sem alterar o resultado da chamada.
Não copia headers, corpos ou parâmetros para o Firebase. URLs das métricas
manuais removem credenciais, queries e fragmentos; segmentos desconhecidos
são substituídos por `_`, evitando IDs ou dados pessoais no caminho.
O tamanho dos corpos não é estimado serializando conteúdo.

O interceptor ignora `ResponseType.stream` (chat SSE), pois receber os headers
não significa que o stream terminou. Para o chat existe o trace
`assistant_first_token`. Outros traces personalizados: `app_start` (métrica
`ms_to_first_screen`, medida desde o `main()`) e `workout_today_ready`. O tempo
de renderização genérico de cada tela Flutter não é medido.

O SDK usa `TELEMETRY_ENABLED`, com o mesmo padrão de release dos outros dois
produtos. A configuração nativa começa com coleta desativada e o Dart a ativa
na inicialização; isso evita coletar antes da decisão, mas pode limitar métricas
de startup anteriores à inicialização. O SDK também oferece instrumentação
nativa automática: seus padrões de URL são definidos pelo Firebase, separados
da sanitização aplicada pelo interceptor. Não interprete métricas automáticas
e manuais do mesmo endpoint como requisições adicionais de usuários.

Depois de publicar, abra **Performance** no Firebase Console e execute ações
como carregar treino e relatórios. As métricas são enviadas em lotes e podem
demorar a aparecer. Não foi adicionada coleta de conteúdo ou informação de saúde.

Referência: [Performance Monitoring Flutter](https://firebase.google.com/docs/perf-mon/flutter/get-started).

## In-App Messaging e Remote Config

`firebase_in_app_messaging` segue o mesmo `TELEMETRY_ENABLED` (coleta nativa
desligada no manifest/Info.plist até o Dart decidir) e fica suprimido durante um
treino em andamento. Campanhas são criadas no console.

Chaves do Remote Config (kill switches `assistant_enabled` e
`execution_analysis_enabled`, faixa `maintenance_message`, lista
`internal_tester_email_hashes`, idade mínima `min_user_age`): ver
[docs/runbooks/firebase-rotina-e-melhorias.md](../../docs/runbooks/firebase-rotina-e-melhorias.md) §3.
