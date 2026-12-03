# Rotina para gerar gráficos e tabelas a partir dos indicadores de
# Ciência e Tecnologia
#
# autor: João Paulo Garcia
# autor: joao.garcia@fjp.mg.gov.br
# --------------------------------------------------------------
# PREPARAÇÃO DO AMBIENTE

library(lattice)

# definir `periodo`, `mapa_paises`, `output_dir` e `exmpl_dir`
source("../rotinas/setup.R", chdir = TRUE)

# Função para ponderar pela população (padrão: 100 mil hab.)
ponderar.pop <- function(
	df,
	pop = dados_pop,
	mult = 1e5,
	ind_pop = "SP.POP.TOTL",
	col_iso = "Country.Code"
) {
	pop_sub <- pop[pop$Indicator.Code == ind_pop, ]
	idx <- match(
		paste(df$cod_pais, df$ano),
		paste(pop_sub[[col_iso]], pop_sub$Year)
	)
	df$valor_pc <- mult * df$valor / pop_sub$Value[idx]
	df
}

# Função para ponderar pelo PIB (padrão: 1 bilhão US$)
#ponderar.pib <- function(
#	df,
#	pib = dados_pib,
#	mult = 1e9,
#	ind_pib = "NY.GDP.MKTP.PP.KD"
#) {

# --------------------------------------------------------------
# LEITURA DAS BASES AUXILIARES (POPULAÇÃO E PIB)

dir_pop <- file.path(input_dir, "WDI_pop_mundial")
arq_pop <- list.files(
	dir_pop,
	pattern = "^API_Download.*_LIST\\.csv$",
	full.names = TRUE
)[1]

if (is.na(arq_pop) || !file.exists(arq_pop)) {
	resposta <- readline(paste0(
		"O arquivo de dados de população (WDI) não foi encontrado.",
		" Deseja baixá-lo agora? (s/n): "
	))
	if (grepl(pattern = "^[SsYy]", resposta)) {
		source(file.path(dl_dir, "pop_WDI.R"), chdir = TRUE)
		arq_pop <- list.files(
			dir_pop,
			pattern = "^API_Download.*_LIST\\.csv$",
			full.names = TRUE
		)[1]
	} else {
		stop("Download cancelado")
	}
}

dados_pop <- read.csv(arq_pop, skip = 4)
dados_pop$ISO2 <- mapa_paises$ISO2[
	match(dados_pop$Country.Code, mapa_paises$ISO3)
]
rm(dir_pop, arq_pop)

dir_pib <- file.path(input_dir, "WDI_PIB_mundial")
arq_pib <- list.files(
	dir_pib,
	pattern = "^API_Download.*_LIST\\.csv$",
	full.names = TRUE
)[1]

if (is.na(arq_pib) || !file.exists(arq_pib)) {
	resposta <- readline(paste0(
		"O arquivo de dados de população (WDI) não foi encontrado.",
		" Deseja baixá-lo agora? (s/n): "
	))
	if (grepl(pattern = "^[SsYy]", resposta)) {
		source(file.path(dl_dir, "PIB_WDI.R"), chdir = TRUE)
		arq_pib <- list.files(
			dir_pib,
			pattern = "^API_Download.*_LIST\\.csv$",
			full.names = TRUE
		)[1]
	} else {
		stop("Download cancelado")
	}
}

dados_pib <- read.csv(arq_pib, skip = 4)
rm(dir_pib, arq_pib)
