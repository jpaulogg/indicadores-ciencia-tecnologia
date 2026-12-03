# Rotina para gerar gráficos e tabelas a partir dos indicadores de
# Ciência e Tecnologia
#
# autor: João Paulo Garcia
# autor: joao.garcia@fjp.mg.gov.br
# --------------------------------------------------------------
# PREPARAÇÃO DO AMBIENTE

# carregar objetos de uso geral, como `periodo` e `mapa_paises`
source("rotinas/setup.R", chdir = TRUE)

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
ponderar.pop <- function(
	df,
	pop = dados_pop,
	mult = 1e5,
	ind_pop = "SP.POP.TOTL",
	col_saida = "valor_pc"
) {
	iso3 <- normalizar_iso3(df$cod_pais)
	pop_sub <- pop[pop$Indicator.Code == ind_pop, ]

	idx <- match(
		paste(iso3, df$ano),
		paste(pop_sub$Country.Code, pop_sub$Year)
	)

	pop_val <- as.numeric(pop_sub$Value[idx])
	df[[col_saida]] <- ifelse(
		pop_val == 0, NA_real_,
		mult * df$valor / pop_val
	)
	df
}

# Função para ponderar indicadores pelo PIB (padrão: 1 bilhão US$)
#ponderar.pib <- function(
#	df,
#	pib = dados_pib,
#	mult = 1e9,
#	ind_pib = "NY.GDP.MKTP.PP.KD"
#) {

# --------------------------------------------------------------
# PRODUÇÃO CIENTÍFICO-TECNOLÓGICA

paises_artigos <- c(
	"Brasil", "África do Sul", "Alemanha", "China", "Coreia do Sul",
	"Estados Unidos", "França", "Itália", "México", "Rússia"
)

artigos_dir <- file.path(output_dir, "CT_ARTIGOS")
artigos_total <- read.csv(
	file.path(artigos_dir, "CT_ARTIGOS_total.csv"),
	colClasses = c("pais" = "factor")
)
artigos_total <- ponderar.pop(artigos_total)

# Tabela - Número de artigos científicos publicados por cem mil
#          habitantes, países selecionados, 2018-2025.

artigos_tot_pc <- artigos_total[
	artigos_total$pais %in% paises_artigos &
	artigos_total$ano %in% 2018:2025,
	c("pais", "ano", "valor")
]

artigos_tot_pc$pais <- droplevels(artigos_tot_pc$pais)
artigos_tot_pc$pais <- relevel(artigos_tot_pc$pais, ref = "Brasil")
artigos_tot_pc <- artigos_tot_pc[order(artigos_tot_pc$pais), ]

tab_artigos_tot_pc <- tapply(
	artigos_tot_pc$valor_pc,
	list(artigos_tot_pc$pais, artigos_tot_pc$ano),
	FUN = function(x) round(x[1], 1)
)

tab_artigos_tot_pc <- cbind(
	Países = rownames(tab_artigos_tot_pc),
	as.data.frame(tab_artigos_tot_pc, check.names = FALSE)
)
rownames(tab_artigos_tot_pc) <- NULL

write.csv(
	tab_artigos_tot_pc,
	file = file.path(exemplos_dir, "tabela_artigos_tot_pc.csv"),
	row.names = FALSE,
	fileEncoding = "UTF-8"
)

# Gráfico – Número de artigos científicos publicados por cem mil
#           habitantes, Brasil, África do Sul, China, México e Rússia,
#           2001-2025.

# Tabela – Depósitos de patentes no escritório USPTO por US$ bilhão
#          de PIB, países selecionados, 2018-2025.

patuspto_dir   <- file.path(output_dir, "CT_PATUSPTO")
patuspto_total <- read.csv(file.path(patuspto_dir, "CT_PATUSPTO_total.csv"))

patuspto_pib <- ponderar_pib(patuspto_total, mult = 1e9)

tab_pat_long <- patuspto_pib[
	patuspto_pib$iso3 %in% paises_artigos &
	patuspto_pib$ano %in% 2018:2025,
]

ordem_paises1 <- mapa_paises$Nome_Completo[
	match(paises_artigos, mapa_paises$ISO3)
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

# Gráfico – Depósitos de patentes no escritório USPTO, por US$ bilhão
#           de PIB, Brasil, África do Sul, China, México e Rússia,
#           2000-2025.

# --------------------------------------------------------------
# EDUCAÇÃO SUPERIOR

grupo1 <- c("DEU", "CAN", "KOR", "USA", "ISR", "JAP", "GBR")
grupo2 <- c("BRA", "ESP", "FRA", "ITA", "MEX", "POR")

# Tabela – Taxa de concluintes em cursos de bacharelado, mestrado
#          ou doutorado por cem mil habitantes, países selecionados,
#          2018-2025.

# Tabela – Percentual de alunos concluintes em cursos de bacharelado (B),
#          mestrado (M) e doutorado (D) em áreas STEM, Brasil e grupos de
#          países, 2018-2025.
# 
#          Nota: Esses agrupamentos foram feitos com base no trabalho de
#                Ribeiro, Bernardes e Albuquerque (2026b).

# Gráfico – Participação percentual de concluintes em cursos de
#           bacharelado em áreas STEM, Brasil e agrupamentos de países,
#           2017-2025.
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
	














