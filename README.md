# Análise de carteira de seguros

Projeto de análise de dados em R sobre uma carteira de seguros fictícia, com bases de **clientes**, **apólices** e **sinistros**. O objetivo é avaliar a composição da carteira, o comportamento dos sinistros e a relação entre prêmio anual e valores solicitados.

**Relatório completo (9 páginas):** [Análise da Carteira de Seguros.pdf](An%C3%A1lise%20da%20Carteira%20de%20Seguros.pdf) · também publicado no [LinkedIn](https://www.linkedin.com/feed/update/urn:li:activity:7510530905602568192/)

## Dados

| Base | Registros | Campos principais |
|---|---:|---|
| `clientes.csv` | 20 | idade, cidade, estado, sexo |
| `apolices.csv` | 25 | produto, prêmio anual, data de início |
| `sinistros.csv` | 18 | tipo, valor solicitado, status |

## Método

1. Leitura e verificação da estrutura e dos tipos de dados.
2. Integração com `dplyr`: `inner_join` entre clientes e apólices (toda apólice pertence a um cliente) e `left_join` com os sinistros, para manter as apólices que não tiveram sinistro.
3. Checagem de consistência com `anti_join` (nenhum sinistro sem apólice correspondente).
4. Indicadores da carteira, dos sinistros e do balanço entre prêmio e valor solicitado por produto.
5. Gráficos em `ggplot2` e relatório em R Markdown.

## Principais resultados

| Produto | Apólices | Prêmio anual (R$) | Sinistros | Valor solicitado (R$) |
|---|---:|---:|---:|---:|
| Auto | 11 | 28.000 | 14 | 79.500 |
| Vida | 7 | 28.100 | 4 | 67.000 |
| Residencial | 7 | 9.800 | 0 | 0 |

```mermaid
xychart-beta
    title "Prêmio anual x valor solicitado em sinistros (R$ mil)"
    x-axis ["Auto", "Vida", "Residencial"]
    y-axis "R$ mil" 0 --> 90
    bar [28.0, 28.1, 9.8]
    bar [79.5, 67.0, 0]
```

- **Auto** concentra o maior número de apólices e também o maior número e o maior valor de sinistros.
- **Vida** tem o maior volume de prêmio anual.
- **Colisão** é o sinistro mais frequente (10 de 18), mas **Doença** tem o maior valor solicitado (R$ 67.000). Frequência e impacto financeiro não caminham necessariamente juntos.
- A **Bahia** concentra o maior volume de prêmio (R$ 43.100).
- Idade média dos clientes: 38,2 anos; a faixa de 30 a 39 anos tem mais apólices.
- Cinco clientes possuem mais de uma apólice.

## Limitações

A base é pequena e não traz despesas, exposição ao risco nem período de observação completo. Os resultados são exploratórios e não permitem conclusões atuariais definitivas sobre a rentabilidade dos produtos.

## Como executar

```r
install.packages("tidyverse")
source("analise_carteira.R")
```

## Ferramentas

R · tidyverse (dplyr, tidyr, readr) · ggplot2 · R Markdown

---

Autor: [Patrick Bonfim](https://github.com/bnfim), estudante de Ciências Atuariais na Universidade Federal do Rio Grande do Norte.
