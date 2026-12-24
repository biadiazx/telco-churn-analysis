-- ----------------------------------------------------------------------------
-- DOSSIÊ EXECUTIVO: O que diferencia os clientes que cancelam?
-- Objetivo: testar se três características dos clientes têm relação com o cancelamento:
--           H1: a forma de pagamento influencia o cancelamento ("PaymentMethod")
--           H2: não ter suporte técnico aumenta o cancelamento ("TechSupport")
--           H3: não ter segurança online aumenta o cancelamento ("OnlineSecurity")
-- Pré-requisito: rodar antes o 00_correcao_tipos.sql (TotalCharges como numeric).
-- Base: Telco Customer Churn (IBM) | SGBD: PostgreSQL
-- ----------------------------------------------------------------------------

-- 1. Taxa de cancelamento por forma de pagamento
--    Em qual forma de pagamento os clientes mais cancelam?
-- Palpite: acho que quem paga com Electronic check e Mailed check cancela mais,
-- porque há mais barreiras para pagar.

SELECT
	"PaymentMethod" AS forma_pagamento,
	"Churn" AS status_cliente,
	COUNT(*) AS total_clientes,
	SUM(COUNT(*)) OVER(PARTITION BY "PaymentMethod") AS total_pagamento,
	ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY "PaymentMethod"), 2) AS taxa_pct
FROM public.wa_fn_usec
GROUP BY
	"PaymentMethod",
	"Churn"
ORDER BY
	"PaymentMethod",
	"Churn";

-- Achado: o palpite se confirmou só pela metade. Electronic check tem a maior taxa de
-- cancelamento (45,29%), quase 3 vezes a do Credit card (15,24%). Mas Mailed check, que
-- também não é automático, ficou em 19,11%, perto das formas automáticas (15,24% e 16,71%).
-- Ou seja, a dificuldade para pagar sozinha não explica: algo mais acontece com quem
-- paga por Electronic check.

-- 2. Taxa de cancelamento por suporte técnico
--    Quem não tem suporte técnico cancela mais?
-- Palpite: acho que quem não tem suporte técnico cancela mais,
-- porque sem ajuda para resolver problemas o cliente vai para o concorrente.
-- Categorias de "TechSupport":
--   No                  = tem internet, mas não contratou suporte técnico
--   Yes                 = tem internet e contratou suporte técnico
--   No internet service = não tem internet (não poderia ter suporte)

SELECT
	"TechSupport" AS suporte_tecnico,
	"Churn" AS status_cliente,
	COUNT(*) AS total_clientes,
	SUM(COUNT(*)) OVER(PARTITION BY "TechSupport") AS total_suporte,
	ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY "TechSupport"), 2) AS taxa_pct
FROM public.wa_fn_usec
GROUP BY
	"TechSupport",
	"Churn"
ORDER BY
	"TechSupport",
	"Churn";

-- Achado: o palpite se confirmou. Quem não contratou suporte técnico cancela quase
-- 3 vezes mais (41,64%) do que quem contratou (15,17%). O grupo "No internet service"
-- ficou fora da comparação porque não tem internet (não poderia ter suporte).

-- Pergunta para investigar (Dia 5): entre quem não tem suporte, a taxa muda
-- conforme o tipo de internet (DSL ou fibra)?

-- 3. Taxa de cancelamento por segurança online
--    Quem não tem segurança online cancela mais?
-- Palpite: acho que quem não tem segurança online cancela mais,
-- porque o cliente precisa confiar no serviço, e sem proteção ele se sente inseguro.
-- Categorias de "OnlineSecurity":
--   No                  = tem internet, mas não contratou segurança online
--   Yes                 = tem internet e contratou segurança online
--   No internet service = não tem internet (não poderia ter segurança online)

SELECT
	"OnlineSecurity" AS seguranca_online,
	"Churn" AS status_cliente,
	COUNT(*) AS total_clientes,
	SUM(COUNT(*)) OVER(PARTITION BY "OnlineSecurity") AS total_seguranca,
	ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY "OnlineSecurity"), 2) AS taxa_pct
FROM public.wa_fn_usec
GROUP BY
	"OnlineSecurity",
	"Churn"
ORDER BY
	"OnlineSecurity",
	"Churn";

-- Achado: o palpite se confirmou. Quem não tem segurança online cancela quase 3 vezes
-- mais (41,77%) do que quem tem (14,61%). O grupo "No internet service" ficou fora da
-- comparação pelo mesmo motivo da H2. A taxa é quase igual à de quem não tem suporte
-- técnico (41,64%), o que pode indicar que os dois serviços remetem a confiança e proteção,
-- ou que são em boa parte os mesmos clientes.

-- Pergunta para investigar (Dia 5): os clientes sem suporte e sem segurança são as mesmas pessoas?