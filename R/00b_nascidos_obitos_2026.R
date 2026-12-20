# Nascidos vivos (SINASC) e óbitos de menores de 6 meses (SIM) por UF e mês, 2021-2026
# Agosto e setembro de 2026 (incompletos ou ausentes nos dados preliminares) são estimados pelo mesmo mês de 2025
# multiplicado pela razão 2026/2025 de janeiro a julho, por UF
# Trecho do atualizar_ate_setembro_2026.R do estudo principal, sem alterações
# Entradas: ../dados/nascidos_uf_mes_2021_2026.csv e ../dados/obitos_sim_uf_mes_m3_m6_2021_2026.csv
# Saídas: data/sinasc_births_uf_month.csv e data/sim_infant_deaths_uf_month.csv

setwd("C:/Users/MARCOS.ANTUNES/OneDrive - PUCRS - BR/Documentações - Marcos/Área de Trabalho/PUCRS/Projetos e pastas existentes/Estudo_SRAG_SIH_SINASC/vsr_pneumonia_study")
library(data.table)
library(lubridate)

fim <- as.Date("2026-09-01")
meses_estimados <- seq(as.Date("2026-08-01"), fim, by = "month")

# estima agosto e setembro de 2026: mesmo mês de 2025 x razão 2026/2025 de janeiro a julho, por UF
completar <- function(x, col) {
  x <- x[month <= fim, .(uf, month, v = get(col))]
  razao <- x[month(month) <= 7 & year(month) %in% 2025:2026, .(v = sum(v)), by = .(uf, ano = year(month))]
  razao <- dcast(razao, uf ~ ano, value.var = "v")[, .(uf, razao = `2026` / `2025`)]
  est <- x[year(month) == 2025, .(uf, month = month %m+% months(12), estimado = v)]
  est <- merge(est[month %in% meses_estimados], razao, by = "uf")[, estimado := estimado * razao]
  est <- merge(est, x, by = c("uf", "month"), all.x = TRUE)
  print(est[, .(registrado = sum(v, na.rm = TRUE), estimado = round(sum(estimado))), by = month])
  x <- rbind(x[!est, on = .(uf, month)], est[, .(uf, month, v = estimado)])
  setnames(x, "v", col)
  x[order(uf, month)]
}

message("\nNascidos vivos (meses completados):")
nasc <- fread("../dados/nascidos_uf_mes_2021_2026.csv")[, .(uf, month = as.Date(mes), births = nascidos)]
fwrite(completar(nasc, "births"), "data/sinasc_births_uf_month.csv")

message("\nÓbitos infantis (meses completados):")
sim <- fread("../dados/obitos_sim_uf_mes_m3_m6_2021_2026.csv")
sim <- sim[, .(uf, month = as.Date(mes), deaths_lt3 = obitos_menor3, deaths_lt6 = obitos_menor6)]
fwrite(merge(completar(sim, "deaths_lt3"), completar(sim, "deaths_lt6"), by = c("uf", "month")),
       "data/sim_infant_deaths_uf_month.csv")
