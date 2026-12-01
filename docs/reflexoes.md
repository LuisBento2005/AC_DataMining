# Reflexões por fase (CRISP-DM)

No fim de cada fase registámos o que decidimos, o que mudou em relação ao que tínhamos pensado e o que faríamos de outra forma.

## 1. Business Understanding

- **Decisões:** três requisitos, cada um com utilizadores, objetivo de negócio e critério de sucesso. A referência é sempre o que os utilizadores já fazem: assumir que a época se repete. A regra principal é prever na véspera do primeiro jogo, por isso cada feature da época *t* só pode usar *t−1, t−2, …*
- **O que mudou:** quando a tarefa (c) foi anunciada, voltámos ao BU para a acrescentar e definir a métrica (deviance de Poisson) e os baselines.
- **O que faríamos diferente:** fixar logo no início os baselines e as métricas das três tarefas. Isso poupou trabalho quando a (c) chegou, mas devia ter estado escrito desde a primeira semana.

## 2. Data Understanding

- **Decisões:** a liga muda muito ao longo do tempo (expansões, ponto por derrota no prolongamento em 1999, shootout em 2005, menos penalidades). Por isso cortámos em 1982, o primeiro ano com remates contra os guarda-redes, e usámos valores relativos à época. Tirámos a tabela do Hall of Fame porque usava informação do futuro.
- **O que mudou:** a DU deu ideias de features que não estavam previstas. Por exemplo, a "sorte" (win% − Pythagorean) reverte à média, e os treinadores contratados há pouco tempo raramente são despedidos a meio da época (o "honeymoon effect").
- **O que faríamos diferente:** fazer a análise com SQL multi-tabela mais cedo. Parte das descobertas só apareceu quando já estávamos na preparação dos dados.

## 3. Data Preparation

- **Decisões:** testámos cada passo com mais de um método (missing values, outliers, redundância, transformações, desbalanceamento, feature selection) e ficámos com o que os resultados justificavam. Tudo o que aprende com os dados é ajustado dentro das épocas de treino de cada passo do walk-forward. O SMOTENC só é aplicado aos folds de treino.
- **O que mudou:** refizemos as secções de redundância e transformações para ficarem mais simples e fáceis de defender, e juntámos as features da (c). A feature selection não melhorou nenhuma tarefa, por isso mantivemos todas as features.
- **O que faríamos diferente:** foi a fase que mais atrasou, fechando a 25 nov em vez de 8 nov. Devíamos ter guardado os datasets de `data/processed/` mais cedo, mesmo incompletos, para a modelação começar em paralelo.

## 4. Modelling

- **Decisões:** o mesmo esquema nas três tarefas: walk-forward com teste em 2000–2009, baselines, 6 a 8 algoritmos com language bias diferente e tuning numa validação interna anterior a 2000.
- **O que mudou:** os erros da modelação levaram-nos de volta à DP. O caso principal foi o histórico dos rookies na (c), que estava preenchido com um valor sem significado. Na (b), o logit do statsmodels não convergia por separação perfeita, e confirmámos os odds ratios com uma regressão de Firth em R.
- **O que faríamos diferente:** usar uma janela de validação maior desde o início. Na (c), três épocas de validação (1997–99) levaram a melhorias que não se confirmaram no teste.

## 5. Evaluation

- **Decisões:** comparámos com testes estatísticos (Friedman, Nemenyi, Wilcoxon por época), analisámos o overfitting e fizemos iterações de melhoria guiadas pelos objetivos de negócio.
- **O que mudou:** a (c) ganhou 0.95 de deviance na validação, mas só 0.06 no teste (p = 0.57). Confirmámos com 7 épocas de validação que era overfitting à validação, e dissemo-lo nos slides. Na (a), o melhor modelo cumpre o critério, mas não é significativamente melhor do que o baseline.
- **O que faríamos diferente:** com só 9 épocas de teste, os testes têm pouca potência. Planeávamos a avaliação a contar com isso, por exemplo testando também por jogador ou por equipa, como fizemos na (c).
