-- ----------------------------------------------------------------------------
-- DOSSIÊ EXECUTIVO: Quais grupos de clientes têm mais risco de cancelar, em ordem?
-- Objetivo: Dar uma posição a cada grupo do mais arriscado ao menos arriscado de cancelamento
--           utilizando a função RANK para testar:
--           RANK risco por forma de pagamento ("PaymentMethod")
--           RANK risco por tipos de contrato ("Contract")
--           RANK das 5 faixas de tempo de casa pela taxa de cancelamento ("tenure")
-- Pré-requisito: rodar antes o 00_correcao_tipos.sql (TotalCharges como numeric).
-- Base: Telco Customer Churn (IBM) | SGBD: PostgreSQL
-- ----------------------------------------------------------------------------

-- 1. RANK risco por forma de pagamento ("PaymentMethod")
--    Qual forma de pagamento tem o maior risco de cancelamento?

WITH risco_por_pagamento AS (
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
)
-- etapa 2: ranking de risco de cancelamento por forma de pagamento
SELECT
	forma_pagamento,
	taxa_pct,
	RANK() OVER(ORDER BY taxa_pct DESC) AS posicao_risco
FROM risco_por_pagamento
WHERE status_cliente = 'Yes'
ORDER BY posicao_risco;

-- Achado: 1º lugar (Electronic check, 45,29%) na posição de risco e o 4º lugar (Credit card, 15,24%).
-- Quase 3 vezes de diferença na taxa de cancelamento entre Electronic check e Credit card.
-- Isso pode indicar que a burocracia de não ser automático interfere na taxa de cancelamento, mas o
-- Mailed check, que também não é automático, ficou em 2º com 19,11%, então devemos analisar o que
-- explica essa diferença.

-- 2. RANK risco por tipo de contrato ("Contract")
--    Qual tipo de contrato tem o maior risco de cancelamento?
WITH risco_por_contrato AS (
	SELECT
		"Contract" AS tipo_contrato,
		"Churn" AS status_cliente,
		COUNT(*) AS total_clientes,
		SUM(COUNT(*)) OVER(PARTITION BY "Contract") AS total_contrato,
		ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY "Contract"), 2) AS taxa_pct
	FROM public.wa_fn_usec
	GROUP BY
		"Contract",
		"Churn"
)
-- etapa 2: ranking de risco de cancelamento por tipo de contrato
SELECT
	tipo_contrato,
	taxa_pct,
	RANK() OVER(ORDER BY taxa_pct DESC) AS posicao_risco
FROM risco_por_contrato
WHERE status_cliente = 'Yes'
ORDER BY posicao_risco;

-- Achado: 1º lugar (Month-to-month, 42,71%) na posição de risco e o 3º lugar (Two year, 2,83%).
-- Cerca de 15 vezes de diferença na taxa de cancelamento entre Month-to-month e Two year.
-- Isso pode indicar que a falta de fidelidade no contrato mês a mês tem relação com a taxa de
-- cancelamento, já que o cliente pode sair a qualquer momento.
