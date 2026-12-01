# Plano de trabalho – G76

## Divisão

Seguimos o CRISP-DM. Cada membro é responsável por uma das tarefas de previsão, do início ao fim, e por uma parte do trabalho comum:

- **João Ferreira**: tarefa (c), Business Understanding, base de dados SQLite, análise estatística, redundância e transformações, funções de avaliação partilhadas, README e slides.
- **Luís Bento**: tarefa (a), integração das tabelas, qualidade dos dados, features das equipas e dos treinadores, sampling, dados desbalanceados, feature selection e segunda ferramenta (R).
- **João Marques**: tarefa (b), EDA com SQL multi-tabela e figuras, missing values e outliers.

A tarefa (c) só é anunciada a meio do semestre. Por isso, a avaliação foi pensada para ser comum às três tarefas: o mesmo esquema walk-forward, as mesmas épocas de teste e a mesma estrutura de notebook. Quando a (c) sair, entra nesse esquema sem refazer nada.

## Organização

- **WhatsApp**: comunicação do dia a dia e combinar quem pega em quê.
- **GitHub**: um branch por tarefa ou fase, integrado no `main` por pull request.
- **Notebooks**: um por fase do CRISP-DM (`00` a `03`) e um por tarefa na modelação (`04a`, `04b`, `04c`), todos com a mesma estrutura.
- **Datasets intermédios**: ficam em `data/processed/`, para cada tarefa de modelação poder avançar sem esperar pelas outras.

## Calendário

| Semana | Fase | João Ferreira | Luís Bento | João Marques | Entregável |
|---|---|---|---|---|---|
| 5–11 out | Setup + BU | Repo, base de dados SQLite, BU | Requirements, organização do README | Perfil das tabelas | `00_business_understanding`, `hockey.db` |
| 12–18 out | DU | Análise estatística (PCA, clustering, testes), eras | Primeiras queries SQL de integração | EDA das equipas e das mudanças de treinador | `01_eda`, `02_statistical_analysis` |
| 19–25 out | DU / DP | Escolha da era, verificação de leakage | Integração dos dados | EDA com SQL multi-tabela e figuras | Era e features candidatas definidas |
| 26 out–1 nov | DP | Features dos jogadores | Qualidade dos dados, features das equipas e dos treinadores | Missing values e outliers | Features de base |
| 2–8 nov | DP | Redundância, transformações, guardar datasets | Sampling, desbalanceamento, feature selection | Revisão da DU e da DP | `03_data_preparation`, `data/processed/` |
| 9–15 nov | Modelação | Walk-forward e baselines comuns; tarefa (c) no BU, DU e DP | (a): baselines e modelos | (b): baselines e modelos com SMOTENC | Setup experimental comum |
| 16–22 nov | Modelação | (c): modelos e tuning | (a): tuning e avaliação | (b): tuning e avaliação | Resultados 2000–2009 |
| 23–29 nov | Avaliação | (c): testes estatísticos, overfitting, melhorias, white-box | O mesmo para a (a), e versão em R da (b) | O mesmo para a (b) | `04a`, `04b`, `04c` |
| 30 nov–4 dez | Entrega | Previsões 2010 da (c), README, slides | Previsões 2010 da (a), slides | Previsões 2010 da (b), slides | Slides e repositório final |

## Quem fez o quê

- **João Ferreira**: `00_business_understanding`, `src/load_db.py`, primeira versão do `01_eda` e do `02_statistical_analysis`, tarefa (c) em todas as fases, secções de redundância, transformações e save do `03`, `04c_modelling_pim`, README e slides.
- **Luís Bento**: integração, qualidade dos dados, features das equipas e dos treinadores, sampling, desbalanceamento e feature selection do `03`, `04a_modelling_ranking` com as previsões de 2010, regressão logística em R (`r/`).
- **João Marques**: SQL multi-tabela e figuras da DU, missing values e outliers do `03`, `04b_modelling_coach`.

## Ajustes ao plano

- A preparação dos dados demorou mais do que o previsto, porque juntámos a tarefa (c) a meio e refizemos as features. Só ficou fechada a 25 de novembro.
- Para compensar, fechámos primeiro o notebook da (c) e usámo-lo como modelo para a (b). A (a) e a (b) foram feitas na última semana de novembro.
