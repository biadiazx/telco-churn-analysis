-- ----------------------------------------------------------------------------
-- DOSSIÊ EXECUTIVO: Quais grupos de clientes têm mais risco de cancelar, em ordem?
-- Objetivo: Dar uma posição a cada grupo do mais arriscado ao menos arriscado de cancelamento
-- utilizando a função RANK para testar:
--           RANK risco por forma de pagamento ("PaymentMethod")
--           RANK risco por tipos de contrato ("Contract")
--           RANK das 5 faixas de tempo de casa pela taxa de cancelamento ("tenure")
-- Pré-requisito: rodar antes o 00_correcao_tipos.sql (TotalCharges como numeric).
-- Base: Telco Customer Churn (IBM) | SGBD: PostgreSQL
-- ----------------------------------------------------------------------------

-- 1. RANK risco por forma de pagamento ("PaymentMethod")
-- Qual forma de pagamento tem o maior risco de cancelamento?

WITH risco_por_pagamento AS (
SELECT 
	"PaymentMethod" AS forma_pagamento,
	"Churn" AS status_cliente,
	COUNT(*) AS total_clientes,
	SUM(COUNT(*)) OVER(PARTITION BY "PaymentMethod") AS total_pagamento,
	ROUND(COUNT(*) * 100.0/SUM(COUNT(*)) OVER(PARTITION BY "PaymentMethod"),2) AS taxa_pct
FROM public.wa_fn_usec 
GROUP BY 
	"PaymentMethod",
	"Churn"
)
-- etapa 2: ranking de risco
SELECT*
FROM risco_por_pagamento