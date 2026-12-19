# Baseline test — Chatwoot v4.19.1 (Community, Enterprise disattivato)

Data: 2026-11-12/13. Ambiente: Docker (Ruby 3.4.4, Node 24.22.1), `DISABLE_ENTERPRISE=true`.

| Suite | Esito |
|---|---|
| Health `/api` | 200, versione 4.19.1, queue_services ok, data_services ok |
| Login `/app/login` | 200 |
| Mailhog `:8025` | 200 |
| RSpec `spec/models` + `spec/policies` (escluso `conversation_spec.rb`) | 1079 esempi, 0 fallimenti, 31 pending |
| RSpec `spec/models/label_spec.rb` (sanity) | 10 esempi, 0 fallimenti |
| Vitest (`pnpm test --run`) | 513 file, 5251 test, tutti passati (1481 s) |

## Problemi noti
1. **`spec/models/conversation_spec.rb:1114` ("reply time calculation flows") si blocca** (CPU ~3%, nessun output, anche in isolamento). Causa non ancora individuata (sospetto: `perform_enqueued_jobs` con job che attendono Redis/rete). Da indagare. Il resto di `conversation_spec.rb` non e' stato eseguito in baseline.
2. **Non eseguiti in baseline:** `spec/services`, `spec/controllers`, `spec/jobs`, `spec/listeners`, `spec/lib`, lint (rubocop, eslint).
3. `docker compose build` in parallelo fallisce: costruire prima `base`.
4. `db:chatwoot_prepare` esegue `annotate` e modifica file tracciati (anche in `enterprise/`): ripristinare con `git checkout`.
5. Primo caricamento pagina ~30 s (compilazione Vite in dev).
6. File con CRLF da checkout Windows rompono gli entrypoint shell.

## Aggiornamento 2026-11-13
| Controllo | Esito |
|---|---|
| ESLint (`pnpm eslint`) | 0 errori, 456 warning (i18n gia' presenti in upstream) |
| RuboCop (intero repo, container) | 3361 file, 54 violazioni (`Rails/Output`, `Rails/Exit`) in 9 file NON applicativi: `docker/entrypoints/helpers/pg_database_url.rb`, `script/*.rb` (6), `spec/rails_helper.rb`, `spec/support/opensearch_check.rb`. Codice app/lib/config/db pulito. |
| App senza `enterprise/` | Avvio OK su export Community: `/api` 200 (4.19.1, queue/data ok); `enterprise` assente, `Enterprise` e `Captain::Document` non definiti, `ChatwootApp.enterprise?` falsy |
| Vitest | 513 file, 5251 test, tutti passati |

Nota: la CI di prodotto esegue RuboCop solo sui file Ruby modificati dalla PR per non ereditare le violazioni upstream.

## RSpec per cartella (2026-11-13, Enterprise disattivato via `DISABLE_ENTERPRISE=true`, directory `enterprise/` ANCORA presente)
Eseguito una cartella per processo, timeout 90 s per test (hook diagnostico) e 25 min per cartella.

| Cartella | Esito |
|---|---|
| actions, channels, config, configs, drops, finders, helpers, initializers, listeners, mailboxes, presenters, views | tutti verdi (27/2/12/3/17/55/101/26/194/96/67/5 test) |
| jobs | 415 test, 0 fallimenti |
| lib | 632 test, 0 fallimenti |
| integration | 0 test |
| dispatchers | esito senza conteggio nel riepilogo: da rieseguire |
| builders | 186 test, **1 fallimento**, 25 min di durata |
| mailers | 150 test, **10 fallimenti** |
| controllers, requests, services | **non eseguiti** (esecuzione interrotta da riavvio del server) |

### Fallimenti analizzati
1. **mailers/confirmation_instructions_spec.rb (10 test):** con `DISABLE_ENTERPRISE=true` ma `enterprise/` presente, Rails carica comunque la vista `enterprise/app/views/devise/mailer/confirmation_instructions.html.erb` (aggiunta ai view path da `config/application.rb`), che chiama `Account#saml_enabled?`, metodo definito solo dal codice Enterprise disattivato. Conclusione: **la variabile non isola Enterprise; va rimossa la directory** (vedi ENTERPRISE_ISOLATION.md). Da riverificare su export senza `enterprise/`.
2. **builders/agent_builder_spec.rb:47:** "Wrong number of arguments. Expected 2 to 3, got 0" nel matcher `have_enqueued_mail`. Passa 12/12 se eseguito da solo, fallisce nella cartella: dipende dall'ordine/stato condiviso. Causa non ancora individuata.
3. **builders: durata 25 min** per 186 test: almeno un test molto lento o in attesa, non individuato (il timeout da 90 s non e' mai scattato).
4. **conversation_spec.rb:1114:** blocco ancora aperto.
5. Un'esecuzione unica di tutte le cartelle insieme si ferma dopo il fallimento n.1 (stesso punto in due tentativi): eseguire per cartella.

## Baseline completa su GitHub Actions (2026-12-19) — AUTORITATIVA
Suite RSpec completa, **senza `enterprise/` e `spec/enterprise/`**, 16 shard su ubuntu-24.04 (workflow `full-backend-tests.yml`, PR #4, run 50480484517).

| Totale esempi | Fallimenti | Pending |
|---|---|---|
| 7494 | **0** | 126 |

Tutti i 16 shard e i 5 controlli di `product-ci.yml` sono verdi. Questa baseline sostituisce i risultati locali parziali sopra.

Conseguenze:
- I fallimenti locali (`builders/agent_builder_spec.rb:47`, i 10 test `mailers` con `DISABLE_ENTERPRISE=true`) e i blocchi (`conversation_spec.rb:1114`) **non si riproducono** su CI con `enterprise/` rimossa: dipendono dall'ambiente locale (Docker su Windows, bind mount lento, `enterprise/` presente) e non dal codice.
- Per i test locali di controller/request usare CI; in locale limitarsi a modelli, servizi mirati e singoli file.