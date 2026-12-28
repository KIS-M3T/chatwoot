# Attribuzioni e licenze

Questo prodotto e' un fork di **Chatwoot** (https://github.com/chatwoot/chatwoot), versione 4.19.1.

- Il codice Community e' distribuito con licenza **MIT**, Copyright (c) 2017-2026 Chatwoot Inc. Il testo completo e' nel file `LICENSE` alla radice del repository e deve essere mantenuto in ogni distribuzione.
- La directory `enterprise/` ha una licenza separata (`enterprise/LICENSE`) e **non fa parte** di questo prodotto: non viene copiata, modificata, distribuita ne' commercializzata. Le build distribuibili la escludono (`script/product/export_community.sh`).
- "Chatwoot" e' un marchio dei rispettivi titolari. Il nome e i loghi del prodotto ("Assistenza Desk", logo in `public/product-assets/`) sono **provvisori e originali**; il marchio definitivo sara' scelto dopo la verifica commerciale e dei marchi esistenti.
- Il branding visibile si imposta a runtime con `rake product:branding` (`ProductBranding`), senza modificare i file upstream.

## Da fare prima del rilascio
- Pagine legali reali (`/legal/termini`, `/legal/privacy`) e titolare del trattamento.
- Parere legale su uso del nome/logo e distribuzione come SaaS.
- Eventuale riferimento "Powered by" richiesto dalla licenza o dalle policy upstream.
