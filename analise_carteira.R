# Análise de carteira de seguros
# Autor: Patrick Bonfim
# Integra as bases de clientes, apólices e sinistros e calcula os
# indicadores da carteira, dos sinistros e do balanço por produto.

library(tidyverse)

# 1. Leitura das bases ----------------------------------------------------
clientes  <- read_csv("clientes.csv")
apolices  <- read_csv("apolices.csv")
sinistros <- read_csv("sinistros.csv")

glimpse(clientes)
glimpse(apolices)
glimpse(sinistros)

# 2. Integração -----------------------------------------------------------
# inner_join: toda apólice pertence a um cliente cadastrado.
carteira <- clientes %>%
  inner_join(apolices, by = "id_cliente")

# Verificação: sinistros sem apólice correspondente (deve retornar zero linhas)
anti_join(sinistros, carteira, by = "id_apolice")

# left_join: mantém as apólices sem sinistro, com valor solicitado igual a zero.
dados <- carteira %>%
  left_join(sinistros, by = "id_apolice") %>%
  mutate(valor_solicitado = replace_na(valor_solicitado, 0))

# Bases auxiliares sem duplicação
por_apolice  <- dados %>% distinct(id_apolice, .keep_all = TRUE)
por_sinistro <- dados %>% filter(!is.na(id_sinistro))

# 3. Análise da carteira --------------------------------------------------
n_distinct(dados$id_cliente)   # clientes
n_distinct(dados$id_apolice)   # apólices

premio_produto <- por_apolice %>%
  group_by(produto) %>%
  summarise(apolices = n(), premio_total = sum(premio_anual)) %>%
  arrange(desc(premio_total))
premio_produto

premio_estado <- por_apolice %>%
  group_by(estado) %>%
  summarise(premio_total = sum(premio_anual)) %>%
  arrange(desc(premio_total))
premio_estado

clientes %>% summarise(idade_media = mean(idade))

faixa_etaria <- por_apolice %>%
  mutate(faixa_etaria = case_when(
    idade < 30 ~ "até 29",
    idade < 40 ~ "30 a 39",
    idade < 50 ~ "40 a 49",
    TRUE       ~ "50 ou mais"
  )) %>%
  count(faixa_etaria, name = "apolices")
faixa_etaria

clientes_mais_de_uma_apolice <- por_apolice %>%
  count(nome, name = "apolices") %>%
  filter(apolices > 1)
clientes_mais_de_uma_apolice

# 4. Análise de sinistros -------------------------------------------------
nrow(por_sinistro)

sinistros_tipo <- por_sinistro %>%
  group_by(tipo_sinistro) %>%
  summarise(quantidade = n(), valor_solicitado = sum(valor_solicitado)) %>%
  arrange(desc(quantidade))
sinistros_tipo

por_sinistro %>% count(status)

sinistros_produto <- por_sinistro %>%
  group_by(produto) %>%
  summarise(quantidade = n(), valor_solicitado = sum(valor_solicitado))
sinistros_produto

# 5. Prêmio x sinistros por produto ---------------------------------------
balanco_produto <- premio_produto %>%
  left_join(sinistros_produto, by = "produto") %>%
  mutate(across(c(quantidade, valor_solicitado), ~ replace_na(.x, 0)),
         sinistralidade = valor_solicitado / premio_total,
         balanco = premio_total - valor_solicitado)
balanco_produto

balanco_produto %>%
  select(produto, premio_total, valor_solicitado) %>%
  pivot_longer(-produto, names_to = "medida", values_to = "valor") %>%
  ggplot(aes(x = produto, y = valor, fill = medida)) +
  geom_col(position = "dodge") +
  scale_fill_manual(values = c("#24405a", "#9aa5b1"),
                    labels = c("Prêmio anual", "Valor solicitado em sinistros")) +
  labs(x = NULL, y = "R$", fill = NULL,
       title = "Prêmio anual x valor solicitado em sinistros, por produto") +
  theme_minimal()
