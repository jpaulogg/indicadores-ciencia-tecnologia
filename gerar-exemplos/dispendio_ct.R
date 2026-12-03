# Rotina para gerar gráficos e tabelas a partir dos indicadores de
# Ciência e Tecnologia
#
# autor: João Paulo Garcia
# autor: joao.garcia@fjp.mg.gov.br
# --------------------------------------------------------------
# PREPARAR AMBIENTE

source("setup_exemplos.R")

dispendio_total <- read.csv(
	file.path(output_dir, "CT_DISPPD", "CT_DISPPD_total.csv"),
	colClasses = c("pais" = "factor")
)
dispendio_tot_pc <- ponderar.pop(dispendio_total)
rm(dispendio_total)

dispendio_executor <- read.csv(
	file.path(output_dir, "CT_DISPPD", "CT_DISPPD_executor.csv"),
	colClasses = c("pais" = "factor")
)
dispendio_exec_pc <- ponderar.pop(dispendio_executor)
rm(dispendio_executor)

dispendio_financiador <- read.csv(
	file.path(output_dir, "CT_DISPPD", "CT_DISPPD_financiador.csv"),
	colClasses = c("pais" = "factor")
)
dispendio_fin_pc <- ponderar.pop(dispendio_financiador)
rm(dispendio_financiador)

# --------------------------------------------------------------
# DISPÊNDIO E FINANCIAMENTO DE C&t E DE P&D

# Tabela – Dispêndio per capita em P&D, em US$ 1,00 correntes de poder de
#          paridade de compra (PPC), países selecionados, 2018-2025.

# Gráfico – Dispêndio per capita internos brutos em P&D, segundo a fonte
#           de financiamento, em US$ 1,00 corrente de PPC, Brasil e grupo
#           de países, 2015-2023.
#
#           Nota: mesmos agrupamentos do gráfico anterior.
	














