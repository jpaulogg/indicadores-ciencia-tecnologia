# Rotina para gerar gráficos e tabelas a partir dos indicadores de
# Ciência e Tecnologia
#
# autor: João Paulo Garcia
# autor: joao.garcia@fjp.mg.gov.br
# --------------------------------------------------------------
# PREPARAÇÃO DO AMBIENTE

# carregar objetos de uso geral, como `periodo` e `mapa_paises`
source("rotinas/setup.R", chdir)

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

# --------------------------------------------------------------
# FUNÇÕES

# Converte códigos ISO2 para ISO3 usando `mapa_paises`
normalizar_iso3 <- function(cod) {
	ifelse(
		nchar(cod) == 2,
		mapa_paises$ISO3[match(cod, mapa_paises$ISO2)],
		cod
	)
}

# Função para ponderar indicadores pela população (padrão: 100 mil hab.)
ponderar_pop <- function(
	df,
	pop = dados_pop,
	mult = 1e5,
	ind_pop = "SP.POP.TOTL"
) {
	df$iso3 <- normalizar_iso3(df$cod_pais)

	pop_sub <- pop[
		pop$Indicator.Code == ind_pop,
		c("Country.Code", "Year", "Value")
	]

	res <- merge(
		df,
		pop_sub,
		by.x = c("iso3", "ano"),
		by.y = c("Country.Code", "Year")
	)

	res$valor_pc <- mult * res$valor / as.numeric(res$Value)
	res$valor_pc[res$Value == 0] <- NA_real_
	res
}

# Função para ponderar indicadores pelo PIB (padrão: 1 bilhão US$)
ponderar_pib <- function(
	df,
	pib = dados_pib,
	mult = 1e9,
	ind_pib = "NY.GDP.MKTP.PP.KD"
) {
	df$iso3 <- ifelse(
		nchar(df$cod_pais) == 2,
		mapa_paises$ISO3[match(df$cod_pais, mapa_paises$ISO2)],
		df$cod_pais
	)

	pib_sub <- pib[
		pib$Indicator.Code == ind_pib,
		c("Country.Code", "Year", "Value")
	]

	res <- merge(
		df,
		pib_sub,
		by.x = c("iso3", "ano"),
		by.y = c("Country.Code", "Year")
	)

	res$valor_pib <- mult * res$valor / as.numeric(res$Value)
	res$valor_pib[res$Value == 0] <- NA_real_
	res
}

# --------------------------------------------------------------
# PRODUÇÃO CIENTÍFICO-TECNOLÓGICA

artigos_dir <- file.path(output_dir, "CT_ARTIGOS")
artigos_total <- read.csv(
	file.path(artigos_dir, "CT_ARTIGOS_total.csv")
)

paises_selecionados1 <- c(
	"BRA", "ZAF", "DEU", "CHN", "KOR", "USA", "FRA", "ITA", "MEX", "RUS"
)

# Tabela - Número de artigos científicos publicados por cem mil habitantes,
#          países selecionados, 2018-2025.

artigos_pc <- ponderar_pop(artigos_total, mult = 1e5)

tab1_long <- artigos_pc[
	artigos_pc$iso3 %in% paises_selecionados1 &
	artigos_pc$ano %in% 2018:2025,
]

ordem_paises1 <- mapa_paises$Nome_Completo[
	match(paises_selecionados1, mapa_paises$ISO3)
]
tab1_long$pais <- factor(tab1_long$pais, levels = ordem_paises1)

mat_tab1 <- tapply(
	tab1_long$valor_pc,
	list(tab1_long$pais, tab1_long$ano),
	FUN = function(x) round(x[1], 1)
)

tabela_1 <- cbind(
	Países = rownames(mat_tab1),
	as.data.frame(mat_tab1, check.names = FALSE)
)
rownames(tabela_1) <- NULL

write.csv2(
	tabela_1,
	file = file.path(exemplos_dir, "tabela_01_artigos_per_capita.csv"),
	row.names = FALSE,
	fileEncoding = "UTF-8"
)

# Gráfico – Número de artigos científicos publicados por cem mil habitantes,
#           Brasil, África do Sul, China, México e Rússia, 2001-2025.

# Tabela – Depósitos de patentes no escritório USPTO por US$ bilhão de PIB,
#          países selecionados, 2018-2025.

patuspto_dir   <- file.path(output_dir, "CT_PATUSPTO")
patuspto_total <- read.csv(file.path(patuspto_dir, "CT_PATUSPTO_total.csv"))

patuspto_pib <- ponderar_pib(patuspto_total, mult = 1e9)

tab_pat_long <- patuspto_pib[
	patuspto_pib$iso3 %in% paises_selecionados1 &
	patuspto_pib$ano %in% 2018:2025,
]

ordem_paises1 <- mapa_paises$Nome_Completo[
	match(paises_selecionados1, mapa_paises$ISO3)
]
tab_pat_long$pais <- factor(tab_pat_long$pais, levels = ordem_paises1)

mat_tab_pat <- tapply(
	tab_pat_long$valor_pib,
	list(tab_pat_long$pais, tab_pat_long$ano),
	FUN = function(x) round(x[1], 2)
)

tabela_patentes <- cbind(
	Países = rownames(mat_tab_pat),
	as.data.frame(mat_tab_pat, check.names = FALSE)
)
rownames(tabela_patentes) <- NULL

# Gráfico – Depósitos de patentes no escritório USPTO por US$ bilhão de PIB,
#           Brasil, África do Sul, China, México e Rússia, 2000-2025.

# --------------------------------------------------------------
# EDUCAÇÃO SUPERIOR

# Tabela – Taxa de concluintes em cursos de bacharelado, mestrado
#          ou doutorado por cem mil habitantes, países selecionados,
#          2018-2025.

# Tabela – Percentual de alunos concluintes em cursos de bacharelado (B),
#          mestrado (M) e doutorado (D) em áreas STEM, Brasil e grupos de
#          países, 2018-2025.
# 
#          Nota: Esses agrupamentos foram feitos com base no trabalho de
#                Ribeiro, Bernardes e Albuquerque (2026b).

grupo1 <- c("DEU", "CAN", "KOR", "USA", "ISR", "JAP", "GBR")
grupo2 <- c("BRA", "ESP", "FRA", "ITA", "MEX", "POR")

# Gráfico – Participação percentual de concluintes em cursos de bacharelado
#           em áreas STEM, Brasil e agrupamentos de países, 2017-2025.
#
#           Nota: mesmos agrupamentos da tabela anterior.

# --------------------------------------------------------------
# DISPÊNDIO E FINANCIAMENTO DE C&t E DE P&D

# Tabela – Dispêndio per capita em P&D, em US$ 1,00 correntes de poder de
#          paridade de compra (PPC), países selecionados, 2018-2025.

# Gráfico – Dispêndio per capita internos brutos em P&D, segundo a fonte
#           de financiamento, em US$ 1,00 corrente de PPC, Brasil e grupo
#           de países, 2015-2023.
#
#           Nota: mesmos agrupamentos do gráfico anterior.
	














