-- ----------------------------------------------------------------------------
-- DOSSIÊ EXECUTIVO: O que diferencia os clientes que cancelam?
-- Objetivo: testar se três características dos clientes têm relação com o cancelamento:
-- H1 A forma de pagamento influencia o cancelamento "PaymentMethod"
-- H2 Não ter suporte técnico aumenta o cancelamento "TechSupport"
-- H3 Não ter segurança online aumenta o cancelamento "OnlineSecurity"
-- Pré-requisito: rodar antes o 00_correcao_tipos.sql (TotalCharges como numeric).
-- Base: Telco Customer Churn (IBM) | SGBD: PostgreSQL
-- ----------------------------------------------------------------------------


	
-- 1. Taxa de cancelamento por forma de pagamento
--    Em qual forma de pagamento os clientes mais cancelam?
-- Palpite: acho que quem paga com Electronic check e Mailed check cancela mais, porque há mais barreiras para pagar.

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