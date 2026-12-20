# Roda todos os scripts na ordem, do zero até o mapa
# Antes de rodar, ajuste o setwd() abaixo e o de cada script para a pasta do repositório no seu computador

setwd("C:/Users/MARCOS.ANTUNES/OneDrive - PUCRS - BR/Documentações - Marcos/Área de Trabalho/PUCRS/Projetos e pastas existentes/Estudo_SRAG_SIH_SINASC/vsr_pneumonia_study")

scripts <- c("R/00b_nascidos_obitos_2026.R",   # nascidos e óbitos por UF e mês (agosto e setembro de 2026 estimados)
             "R/02_sih.R",                     # internações por bronquiolite e pneumonia em < 6 meses (SIH-SUS)
             "R/01_sivep_gripe.R",             # SRAG hospitalizada em < 6 meses (SIVEP-Gripe)
             "R/03_monthly_series.R",          # série mensal do Brasil e correção de atraso
             "R/04_its_models.R",              # ITS sem controle no Brasil (inclui as versões com correção de atraso)
             "R/07_serie_controle_6a11m.R",    # série controle de 6 a 11 meses (Brasil)
             "R/08_its_controlada_6a11m.R",    # ITS controlada no Brasil
             "R/09_series_uf_lt6_6a11m.R",     # séries por UF dos dois grupos, com SRAG por influenza
             "R/10_modelos_brasil_regiao_uf.R",# todos os modelos para Brasil, regiões e UF, e figuras
             "R/11_metanalise_uf.R",           # metanálise, estimativas suavizadas e metarregressão
             "R/12_mapa_uf.R")                 # mapa por UF

for (f in scripts) {
  message("\n---- ", f, " (", format(Sys.time(), "%H:%M"), ")")
  source(f, encoding = "UTF-8")
}
