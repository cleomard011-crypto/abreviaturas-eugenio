# Estudo sobre a utilização de abreviaturas

## 1. O que é uma abreviatura

Uma abreviatura é uma forma de escrever uma palavra com menos letras do que as que ela tem normalmente. O dicionário Priberam define-a como o "modo de escrever uma palavra com menos letras que as requeridas pelos sons e articulações que tem" [1]. Exemplos do dia a dia são "prof." para "professor" ou "Dr." para "Doutor".

Há várias maneiras de criar uma abreviatura. As duas que vou usar neste trabalho são:

- **Truncagem:** fica-se só com o início da palavra (o prefixo). Exemplo: "prof" para "professor", "sis" para "sistema".
- **Contração:** tiram-se letras do meio da palavra, neste trabalho as vogais. Exemplo: "cmncç" para "comunicação", "sstm" para "sistema".

Uma abreviatura só é útil se quem a escreve se lembrar dela e se não houver dúvida sobre a palavra que representa.

## 2. Abreviaturas na comunicação aumentativa e alternativa

A comunicação aumentativa e alternativa (CAA) junta as ferramentas e estratégias usadas por pessoas que não conseguem comunicar bem pela fala ou pela escrita normal, por exemplo por causa de paralisia cerebral ou de doenças como a ELA [2]. Muitas destas pessoas escrevem devagar, porque cada tecla custa esforço físico (um varrimento, um movimento dos olhos, um interruptor). Por isso, a velocidade de comunicação é muito importante, sobretudo quando é preciso pedir alguma coisa ou passar informação [2].

Para escrever mais depressa, os sistemas de CAA usam técnicas de aceleração. As mais conhecidas são:

- **Predição de palavras:** o sistema sugere palavras enquanto a pessoa escreve.
- **Expansão de abreviaturas:** a pessoa escreve um código curto e o sistema troca-o pela palavra ou frase completa. Por exemplo, escreve "obg" e aparece "obrigado".

Vanderheiden e Kelso [3] compararam várias estratégias de expansão de abreviaturas e mostraram que a poupança real depende muito do tamanho das palavras e de quantas teclas é preciso carregar, e não só de quantas palavras o dicionário cobre. Higginbotham [4] comparou cinco sistemas de CAA e encontrou diferenças grandes na poupança de teclas entre eles, o que mostra que a forma como as abreviaturas e a predição são feitas tem muito peso no resultado.

O **Eugénio** é um sistema de CAA gratuito para português europeu, desenvolvido pelo LabSI2 do IPBeja e pelo INESC-ID/IST [5]. Tem predição de palavras e de frases, pictogramas e adaptação ao contexto (local, hora, interlocutor) [5]. Segundo os autores, em certas configurações a predição de palavras do Eugénio chegou a poupar 51% dos caracteres [6]. Noutro estudo do mesmo grupo, um utilizador de CAA chegou a 7,2 palavras por minuto ao juntar predição de frases à predição de palavras [7]. Estes números mostram que, mesmo com ajuda, a escrita continua lenta, e por isso vale a pena estudar outras formas de reduzir o número de teclas, como os dicionários de abreviaturas que este trabalho vai gerar.

## 3. Vantagens e limitações

**Vantagens:**

- Menos teclas para escrever a mesma mensagem, logo menos esforço físico e menos cansaço.
- Mais rapidez, o que ajuda a pessoa a participar numa conversa sem ficar para trás.
- Funcionam bem com palavras e frases que se usam muitas vezes (nomes, cumprimentos, pedidos frequentes).
- São previsíveis: a mesma abreviatura dá sempre a mesma palavra, ao contrário da predição, que muda as sugestões.

**Limitações:**

- **Memória:** a pessoa tem de decorar as abreviaturas. Quanto maior o dicionário, mais difícil é lembrar-se de todas. Cai et al. [8] referem que o esforço mental de transformar a frase em abreviatura é significativo e que é preciso tempo de treino.
- **Ambiguidade:** duas palavras diferentes podem dar a mesma abreviatura. Por exemplo, com contração "casa" e "caso" dão ambas "cs". Na truncagem, prefixos muito curtos também chocam entre si.
- **Conflito com palavras normais:** uma abreviatura pode ser igual a uma palavra verdadeira (por exemplo "com"), e o sistema troca-a quando não devia.
- **Abreviaturas pouco intuitivas:** a contração pode gerar sequências de consoantes difíceis de ler e de lembrar.
- **A poupança no papel nem sempre é igual à real:** no estudo de Cai et al. [8], a poupança medida com utilizadores reais foi bem menor do que a das simulações, sobretudo por causa de erros dos utilizadores.

## 4. Impacto na redução do esforço de escrita

O esforço de escrita pode ser medido pelo número de caracteres (ou teclas) que é preciso escrever. A fórmula do enunciado é:

```
Poupança (%) = (Caracteres_original - Caracteres_abreviado) / Caracteres_original × 100
```

Um exemplo simples: "comunicação" tem 11 letras. Se for escrita como "com", passa a ter 3. A poupança nessa palavra é (11 - 3) / 11 × 100 ≈ 72,7%. Num texto inteiro a poupança é bem menor, porque nem todas as palavras têm abreviatura e as palavras curtas (como "o", "de", "a") quase não poupam nada.

Os estudos mostram que as técnicas de aceleração podem poupar mais ou menos metade das teclas: cerca de 51% no Eugénio com predição de palavras [6], e valores entre 48% e 66% em simulação no estudo de Cai et al. [8]. Mas também mostram que poupar teclas não quer dizer automaticamente escrever mais depressa, porque a pessoa perde tempo a pensar na abreviatura ou a corrigir erros [3][8].

Por isso, neste trabalho, além de calcular a poupança de caracteres de cada método, vou ter em conta se as abreviaturas são fáceis de lembrar e se não criam confusão entre palavras.

## 5. O equilíbrio certo e a escolha do método 3

Com este estudo percebi que abreviar não é só encurtar palavras. Para uma ou outra palavra é fácil, mas num texto inteiro a pessoa pode demorar a lembrar-se de todas as abreviaturas, e ainda há choques: há palavras parecidas e, pior, há abreviaturas parecidas entre si, o que gera confusão. O objetivo é encontrar o ponto de equilíbrio (o "sweet spot") entre três coisas que puxam em sentidos diferentes:

- **Poupança:** quanto mais curta a abreviatura, menos teclas.
- **Memória:** abreviaturas estranhas ou demasiadas são difíceis de lembrar, e a pessoa perde tempo.
- **Ambiguidade:** duas palavras não podem ficar com a mesma abreviatura.

É por isso que o enunciado pede para comparar não só a poupança, mas também o quão intuitivas são as abreviaturas de cada método.

Foi com esta ideia que escolhi o **método 3: abreviar só as palavras frequentes e longas**. Em vez de criar uma abreviatura para todas as palavras do corpus, o script conta quantas vezes cada palavra aparece no conjunto de treino e quantas letras tem, e fica só com as que dão mais poupança. As palavras curtas, como "de", "o" ou "que", ficam de fora, porque quase não poupam nada mesmo sendo muito usadas. As palavras longas mas raras também ficam de fora, porque não compensa decorar uma abreviatura que quase nunca se usa.

Esta escolha tem apoio na literatura: Vanderheiden e Kelso [3] mostraram que a poupança real depende ao mesmo tempo da frequência das palavras e do seu tamanho, e não só de quantas palavras o dicionário cobre.

A ideia é conseguir uma poupança perto da dos outros métodos, mas com um dicionário bem mais pequeno, ou seja, menos abreviaturas para decorar e menos risco de confusão. Os detalhes (como juntar frequência e tamanho e como resolver os choques entre abreviaturas) ficam para a secção de implementação do método 3.

## Referências bibliográficas

[1] Priberam. (s.d.). Abreviatura. Em *Dicionário Priberam da Língua Portuguesa*. https://dicionario.priberam.org/abreviatura

[2] Beukelman, D. R., & Light, J. C. (2020). *Augmentative & Alternative Communication: Supporting Children and Adults with Complex Communication Needs* (5.ª ed.). Paul H. Brookes Publishing.

[3] Vanderheiden, G., & Kelso, D. (1987). Comparative analysis of fixed-vocabulary communication acceleration techniques. *Augmentative and Alternative Communication*, 3(4), 196–206. https://doi.org/10.1080/07434618712331274519

[4] Higginbotham, D. J. (1992). Evaluation of keystroke savings across five assistive communication technologies. *Augmentative and Alternative Communication*, 8(4), 258–272. https://doi.org/10.1080/07434619212331276303

[5] LabSI2 – IPBeja. (s.d.). *Eugénio*. https://labsi2.ipbeja.pt/eugenio/

[6] Garcia, L., & Oliveira, L. (s.d.). *Sistema de CAA com Adaptação ao Contexto Físico*. Repositório Digital do IPBeja. https://core.ac.uk/download/154166725.pdf (o valor de 51% vem de Garcia, L., & Oliveira, L. (2004). Quantitative Evaluation of a Portuguese Word Predictor. *11th Biennial Conference of ISAAC*, Natal, Brasil.)

[7] Garcia, L., Oliveira, L., & Matos, D. (2014). Word and sentence prediction: Using the best of the two worlds to assist AAC users. *Technology and Disability*, 26(2–3), 79–91. https://doi.org/10.3233/TAD-140406

[8] Cai, S., Venugopalan, S., Seaver, K., et al. (2024). Using large language models to accelerate communication for eye gaze typing users with ALS. *Nature Communications*, 15, 9449. https://doi.org/10.1038/s41467-024-53873-3
