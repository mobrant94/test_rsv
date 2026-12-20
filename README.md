# Impacto da vacinação materna contra o VSR e do nirsevimabe nas internações de lactentes no Brasil

Scripts em R da série temporal interrompida (ITS) que estima o impacto da vacinação materna contra o vírus sincicial respiratório (VSR, desde dezembro de 2025) e do nirsevimabe (desde fevereiro de 2026) sobre as internações de menores de 6 meses no Brasil, com e sem controles negativos, para o Brasil, as cinco regiões e as 27 unidades da federação (UF).

- **Período:** janeiro de 2022 a setembro de 2026. Referência: 2022 a 2025; pós-intervenção: janeiro a setembro de 2026.
- **Desfechos primários:** internações por bronquiolite (J21) e pneumonia (J12–J18) no SIH-SUS; SRAG por VSR, UTI, ventilação mecânica invasiva e óbito por SRAG por VSR no SIVEP-Gripe.
- **Desfechos secundários:** os mesmos para a SRAG de qualquer etiologia.
- **Controles negativos:** crianças de 6 a 11 meses (controle de população) e SRAG por influenza (controle de desfecho).

## Estrutura

```
R/
  00_setup.R                      parâmetros do estudo (datas, UFs, arquivos) e funções auxiliares
  00b_nascidos_obitos_2026.R      nascidos e óbitos < 6 meses por UF e mês; agosto e setembro de 2026 estimados
  01_sivep_gripe.R                SRAG hospitalizada em < 6 meses (SIVEP-Gripe)
  02_sih.R                        internações por bronquiolite e pneumonia em < 6 meses (SIH-SUS, microdatasus)
  03_monthly_series.R             série mensal do Brasil, população e correção do atraso de registro
  04_its_models.R                 ITS sem controle no Brasil, incluindo as versões com correção de atraso
  07_serie_controle_6a11m.R       série controle de 6 a 11 meses no Brasil
  08_its_controlada_6a11m.R       ITS controlada no Brasil
  09_series_uf_lt6_6a11m.R        séries mensais por UF dos dois grupos, incluindo a SRAG por influenza
  10_modelos_brasil_regiao_uf.R   todos os modelos para Brasil, regiões e UF, e as figuras
  11_metanalise_uf.R              metanálise de efeitos aleatórios, estimativas suavizadas (BLUP) e metarregressão
  12_mapa_uf.R                    mapa do Brasil por UF com as estimativas suavizadas
  rodar_tudo.R                    roda os scripts na ordem
data/
  ans_coverage_lt1_uf.csv         cobertura de planos de saúde em < 1 ano por UF (ANS)
```

Os scripts 05 e 06 do estudo principal (aleitamento e figuras do manuscrito) não fazem parte desta análise e não estão no repositório.

## Ordem de execução

| Ordem | Script | Entrada | Saída |
|---|---|---|---|
| 1 | `00b_nascidos_obitos_2026.R` | `../dados/nascidos_uf_mes_2021_2026.csv`, `../dados/obitos_sim_uf_mes_m3_m6_2021_2026.csv` | `data/sinasc_births_uf_month.csv`, `data/sim_infant_deaths_uf_month.csv` |
| 2 | `02_sih.R` | SIH-RD baixado com microdatasus (só os meses que faltam) | `data/raw/sih/RD*.rds`, `data/processed/sih_cases.rds` |
| 3 | `01_sivep_gripe.R` | INFLUD22 a INFLUD26 em `../dados` | `data/processed/sivep_cases.rds` |
| 4 | `03_monthly_series.R` | saídas de 1 a 3 e `data/ans_coverage_lt1_uf.csv` | `data/brazil_monthly_series.csv` |
| 5 | `04_its_models.R` | `data/brazil_monthly_series.csv` | `output/tables/its_results.csv` |
| 6 | `07_serie_controle_6a11m.R` | `data/raw/sih`, INFLUD, nascidos e óbitos | `data/controle_6a11m/serie_controle_6a11m.csv` |
| 7 | `08_its_controlada_6a11m.R` | séries do Brasil e do controle | `output/tables/its_controlada_6a11m.csv` |
| 8 | `09_series_uf_lt6_6a11m.R` | arquivos processados, `data/raw/sih` e INFLUD | `data/controle_6a11m/series_uf_lt6_6a11m.csv` |
| 9 | `10_modelos_brasil_regiao_uf.R` | `series_uf_lt6_6a11m.csv` | `output/relatorio_modelos/resultados_modelos.csv`, `esperado_mensal.csv`, `sazonalidade.csv` e figuras |
| 10 | `11_metanalise_uf.R` | `resultados_modelos.csv`, `sazonalidade.csv` | `metanalise_combinada.csv`, `metanalise_blup_uf.csv`, `metarregressao.csv` e figuras |
| 11 | `12_mapa_uf.R` | `metanalise_blup_uf.csv` | `figuras/mapa_brasil_uf_ctl_no_trend.png` |

Os dados brutos não estão no repositório. Os INFLUD do SIVEP-Gripe vêm do OpenDataSUS, o SIH-RD é baixado pelo `02_sih.R`, e os nascidos e óbitos por UF e mês vêm do SINASC e do SIM (2026 preliminar). Cada script começa com `setwd()` apontando para a pasta do estudo; ajuste esse caminho antes de rodar.

**Tempo aproximado:**
- `02_sih.R`: de minutos a horas, conforme o número de meses que falta baixar.
- `07` e `09`: 15 a 30 minutos cada, porque leem todos os arquivos do SIH e os INFLUD.
- `10`: 5 a 10 minutos.
- Os demais: menos de 1 minuto.

## Notas técnicas

### Grupos e denominadores
- **Idade:** calculada pela data de nascimento na data da internação ou do início dos sintomas. Sem data de nascimento, usa-se a idade registrada.
- **População de menores de 6 meses:** nascidos vivos dos 6 meses anteriores menos os óbitos de menores de 6 meses, com metade do peso no primeiro e no último mês.
- **População de 6 a 11 meses:** nascidos de 6 a 12 meses antes, com o mesmo esquema de pesos, vezes a sobrevivência aos 6 meses observada em 2022–2025.
- **Desfechos do SIH-SUS:** a população é multiplicada por (1 − cobertura ANS de < 1 ano), interpolada por mês, para representar quem depende do SUS.
- **Óbitos:** corrigidos pela proporção de casos sem evolução registrada (óbitos × casos / casos com evolução conhecida).
- **SIH duplicado:** a mesma AIH apresentada em mais de um processamento entra uma vez só (o primeiro processamento).

### ITS sem grupo controle (`04` e `10`)
Regressão binomial negativa (`MASS::glm.nb`; quasi-Poisson se não convergir):

```
y ~ tendência + factor(mês do ano) + post + offset(log(população))
```

`post` = 1 nos meses de 2026. O efeito é 100 × (exp(β_post) − 1). O esperado é o observado dividido por exp(β_post). O IC 95% usa Newey–West (`sandwich::NeweyWest`, lag 12, `prewhite = FALSE`, `adjust = TRUE`).

| Nome | Tendência |
|---|---|
| `spline_23_25` | `t + k23 + k25` (nós em jan/2023 e jan/2025) |
| `spline_23_24` | `t + k23 + k24` |
| `spline_23` | `t + k23` |
| `linear` | `time_c` (2022–2025) |
| `linear_2023`, `linear_2024` | `time_c`, com a série começando em 2023 ou 2024 |
| `quadratic` | `time_c + time_c²` |
| `no_trend` | nenhuma (só a sazonalidade) |

`t` é o tempo em anos desde jan/2022, e `kXX = max(0, meses desde jan/20XX) / 12`. A inclinação do último segmento é a que se projeta para 2026.

### ITS controlada (`08` e `10`)
Regressão quasi-binomial da proporção mensal de eventos em < 6 meses entre os eventos dos dois grupos:

```
cbind(y_<6m, y_6-11m) ~ tendência + factor(mês do ano) + post + offset(log(pop_<6m / pop_6-11m))
```

exp(β_post) é a razão entre as razões de taxas (< 6 meses / 6 a 11 meses) de 2026 e de 2022–2025. Variações comuns aos dois grupos se cancelam, como a intensidade da temporada, a testagem e o atraso de processamento. A especificação `ctl_no_trend` pressupõe que a razão entre os grupos manteria o padrão sazonal do período de referência. As demais (`ctl_linear`, `ctl_spline_23`, `ctl_spline_23_24` e `ctl_spline_23_25`) permitem uma tendência nessa razão.

### Controles negativos
- **De população: crianças de 6 a 11 meses.** Passam pela mesma temporada e pelo mesmo sistema de registro que os menores de 6 meses, mas não são alvo direto das intervenções.
- **De desfecho: SRAG por influenza** (`sari_flu`), que as intervenções contra o VSR não previnem. Todos os modelos são aplicados a esse desfecho. Uma "redução" significativa indica viés de especificação.

### Regiões, UF e metanálise (`10` a `12`)
- **Ajuste:** os mesmos modelos são ajustados em cada região e UF. Não são ajustadas as combinações com menos de 30 eventos no período de referência ou menos de 5 em 2026 (aparecem como "dados insuficientes").
- **Metanálise:** as estimativas das UF (log da razão de taxas e erro padrão de Newey–West) são combinadas por efeitos aleatórios (`metafor::rma`, REML), com estimativa combinada, intervalo de predição, τ², I² e teste Q. As estimativas suavizadas por UF vêm de `blup()`.
- **Metarregressão:** três moderadores:
  - região;
  - pico da SRAG por VSR até maio, ou em junho e depois;
  - % dos casos nos 3 meses consecutivos de maior volume.
- **Óbitos:** ficam fora da metanálise, porque há poucos eventos por UF.
- **Mapa:** malha estadual do IBGE de 2020 (`geobr`), salva em `data/malhas_ibge.rds` na primeira execução.

### Correção do atraso de registro (só Brasil, `03` e `04`)
Os meses de 2026 são completados pela distribuição histórica do atraso, usando os anos de 2022 a 2025:
- **SIH-SUS:** proporção de internações apresentadas até cada mês de processamento, por UF e diagnóstico.
- **SIVEP-Gripe:** proporção de casos digitados (e, para o VSR, com resultado positivo) dentro do intervalo até a extração.

## Pacotes

`data.table`, `lubridate`, `microdatasus` (≥ 3.0.0), `MASS`, `sandwich`, `metafor`, `ggplot2`, `sf`, `geobr`, `ggrepel`, `scales`. O `11` e o `12` instalam `metafor`, `geobr`, `sf` e `ggrepel` se faltarem.
