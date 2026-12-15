-- Señal indirecta de castigos de cartera
-- Tarjetas de crédito (unicap = 2), bancos (tipo_entidad = 1), renglón TOTAL (renglon = 5)
-- Banco de Bogotá (codigo_entidad = 1) y Banco Falabella (codigo_entidad = 56), 2023-2025
--
-- Un castigo saca de la cartera las deudas que el banco considera
-- irrecuperables. Cuando ocurre, en el mismo mes caen a la vez:
--   - la cartera con mora mayor a 6 meses,
--   - el saldo en calificación E,
--   - el número de clientes morosos,
-- sin que crezca la cartera vigente (es decir, no es porque los clientes pagaron).
-- La fuente no informa los castigos; esta consulta solo muestra meses
-- compatibles con un castigo.

WITH mensual AS (
    SELECT
        codigo_entidad,
        MAX(nombreentidad) AS banco,
        fecha_corte,
        SUM(clientes_morosos) AS clientes_morosos,
        SUM(_9_vencida_6_meses) AS mora_mayor_6_meses,
        SUM(saldo_e) AS saldo_e,
        SUM(saldo_cartera) AS cartera_total,
        SUM(saldo_vigente) AS cartera_vigente
    FROM `estudia-datos-515116.mart.fct_cartera`
    WHERE tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5
        AND codigo_entidad IN (1, 56)
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'
    GROUP BY codigo_entidad, fecha_corte
),

variaciones AS (
    SELECT
        *,
        SAFE_DIVIDE(clientes_morosos - LAG(clientes_morosos) OVER w,
                    LAG(clientes_morosos) OVER w) * 100 AS var_morosos_pct,
        SAFE_DIVIDE(mora_mayor_6_meses - LAG(mora_mayor_6_meses) OVER w,
                    LAG(mora_mayor_6_meses) OVER w) * 100 AS var_mora_6m_pct,
        SAFE_DIVIDE(saldo_e - LAG(saldo_e) OVER w,
                    LAG(saldo_e) OVER w) * 100 AS var_saldo_e_pct,
        SAFE_DIVIDE(cartera_vigente - LAG(cartera_vigente) OVER w,
                    LAG(cartera_vigente) OVER w) * 100 AS var_vigente_pct
    FROM mensual
    WINDOW w AS (PARTITION BY codigo_entidad ORDER BY fecha_corte)
)

SELECT
    banco,
    fecha_corte,
    clientes_morosos,
    ROUND(var_morosos_pct, 1) AS var_morosos_pct,
    ROUND(var_mora_6m_pct, 1) AS var_mora_6m_pct,
    ROUND(var_saldo_e_pct, 1) AS var_saldo_e_pct,
    ROUND(var_vigente_pct, 1) AS var_vigente_pct,
    -- Mes compatible con castigo: caen fuerte la mora > 6 meses y el saldo E,
    -- bajan los morosos y la cartera vigente no crece más de 2 %.
    (var_mora_6m_pct <= -20
        AND var_saldo_e_pct <= -20
        AND var_morosos_pct < 0
        AND var_vigente_pct <= 2) AS posible_castigo
FROM variaciones
ORDER BY banco, fecha_corte;
