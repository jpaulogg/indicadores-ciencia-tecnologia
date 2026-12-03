# Rotina para gerar gráficos e tabelas a partir dos indicadores de
# Ciência e Tecnologia
#
# autor: João Paulo Garcia
# autor: joao.garcia@fjp.mg.gov.br
# --------------------------------------------------------------
# PREPARAÇÃO DO AMBIENTE

library(lattice)

# definir objetos: `periodo`, `mapa_paises`, `output_dir` e `exmpl_dir`
source("rotinas/setup.R", chdir = TRUE)

# Função para ponderar indicadores pela população (padrão: 100 mil hab.)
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

# Função para ponderar indicadores pelo PIB (padrão: 1 bilhão US$)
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

# --------------------------------------------------------------
# PRODUÇÃO CIENTÍFICO-TECNOLÓGICA

paises_artigos <- c(
	"África do Sul", "Brasil", "Alemanha", "China", "Coreia do Sul",
	"Estados Unidos", "França", "Itália", "México", "Rússia"
)
# remover marcas dos ticks
artigos_total <- read.csv(
	file.path(output_dir, "CT_ARTIGOS", "CT_ARTIGOS_total.csv"),
	colClasses = c("pais" = "factor")
)
artigos_tot_pc <- ponderar.pop(artigos_total, col_iso = "ISO2")
rm(artigos_total)

# Tabela - Número de artigos científicos publicados por cem mil
#          habitantes, países selecionados, 2018-2025.

tab_artigos <- artigos_tot_pc[
	artigos_tot_pc$pais %in% paises_artigos &
	artigos_tot_pc$ano %in% 2018:2025,
	c("pais", "ano", "valor_pc")
]

tab_artigos$pais <- droplevels(tab_artigos$pais)
#tab_artigos <- tab_artigos[order(tab_artigos$pais), ]

tab_artigos <- tapply(
	tab_artigos$valor_pc,
	list(tab_artigos$pais, tab_artigos$ano),
	FUN = function(x) round(x[1], 1)
)

tab_artigos <- cbind(
	Países = rownames(tab_artigos),
	as.data.frame(tab_artigos, check.names = FALSE)
)
rownames(tab_artigos) <- NULL

write.csv(
	tab_artigos,
	file = file.path(exmpl_dir, "tabela_artigos.csv"),
	row.names = FALSE,
	fileEncoding = "UTF-8"
)

# Gráfico – Número de artigos científicos publicados por cem mil
#           habitantes, Brasil, África do Sul, China, México e Rússia,
#           2001-2025.

cores_graf <- c(
	"Brasil"        = "#5672B2",
	"África do Sul" = "#2B2B2B",
	"China"         = "#C5AE66",
	"México"        = "#7F9A83",
	"Rússia"        = "#B85450"
)

graf_artigos <- artigos_tot_pc[
	artigos_tot_pc$pais %in% names(cores_graf)
	c("pais", "ano", "valor_pc")
]
graf_artigos$pais <- droplevels(graf_artigos$pais)

niveis    <- levels(graf_artigos$pais)
cores_ord <- cores_graf[niveis]
pch_ord   <- ifelse(niveis == "Brasil", 19, NA)   # "19" = círculo sólido
tipo_leg  <- ifelse(niveis == "Brasil", "o", "l") # cículo e linha

p <- xyplot(
	# configurações do gráfico
	valor_pc ~ ano,
	data = graf_artigos,
	groups = pais,
	type = c("l", "p"),   # combina linhas e pontos
	pch = pch_ord,        # plotting character
	cex = 0.85,           # character expansion (85% do padrão)
	lwd = 2,              # line width (200% do padrão)
	col = cores_ord,
	# configurações dos eixos e escalas
	xlim = c(1999.8, 2025.2),     # adicionar folga nos extremos do eixo
	ylim = c(0, 80),
	xlab = list("Anos", cex = 0.9),
	ylab = list("Artigos científicos por cem mil habitantes", cex = 0.9),
	scales = list(
		x = list(
			at = seq(2005, 2025, 5),  # rótulos de 5 em 5 anos
			tck = 0,                  # remover grades verticais
			axs = "r",  # "i" utiliza folga padrão, ao invés de xlim
			cex = 0.85
		),
		y = list(at = seq(0, 80, 20), tck = 0, axs = "r", cex = 0.85)
	),
	par.settings = list(
		axis.line = list(col = "transparent")
	),
	# configurações da legenda
	key = list(
		space = "top",
		columns = 5,
		size = 2.2,
		between = 0.5,
		between.columns = 1.2,
		text = list(niveis, cex = 0.8),
		lines = list(
			col = cores_ord,
			lwd = 2.2,
			type = tipo_leg,  # legenda: círculo sólido para o Brasil
			pch = pch_ord,    # pontos:  círculo sólido para o Brasil
			cex = 0.85
		)
	),
	# executar os desenhos do gráfico
	panel = function(...) {
		panel.abline(h = seq(0, 100, 25), col = "#D9D9D9", lwd = 0.8)
		panel.abline(v = seq(2000, 2025, 5), col = "#D9D9D9", lwd = 0.8)
		panel.abline(h = 0, col = "#4D4D4D", lwd = 1)
		panel.xyplot(...)
	}
)

p

# Salvar em arquivo:
png(
	filename = file.path(exmpl_dir, "grafico_artigos.png"),
	width = 7.5,
	height = 4.5,
	units = "in",
	res = 300
)
print(p)
dev.off()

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
	














