# Rotina para gerar gráficos e tabelas a partir dos indicadores de
# Ciência e Tecnologia
#
# autor: João Paulo Garcia
# autor: joao.garcia@fjp.mg.gov.br
# --------------------------------------------------------------
# PREPARAR AMBIENTE

source("setup_exemplos.R")

paises_sel <- c(
	"Alemanha", "Brasil", "Canadá", "Coreia do Sul", "Espanha",
	"Estados Unidos", "França", "Israel", "Itália", "Japão",
	"México", "Portugal", "Reino Unido"
)

areas_stem <- c(
	"Natural sciences, mathematics and statistics",
	"Information and Communication Technologies (ICTs)",
	"Engineering, manufacturing and construction"
)

bachareis_campo <- read.csv(
	file.path(output_dir, "CT_BACHAREIS", "CT_BACHAREIS_campo.csv"),
	colClasses = c("pais" = "factor")
)
bachareis_campo_pc <- ponderar.pop(bachareis_campo)
rm(bachareis_campo)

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

# Gráfico – Participação percentual de concluintes em cursos de
#           bacharelado em áreas STEM, Brasil e agrupamentos de países,
#           2017-2025.
#
#           Nota: mesmos agrupamentos da tabela anterior.
