# Passo 4 – Abordagem 3: Método próprio (palavras frequentes e compridas)

## 1. O que é

Este é o método próprio, escolhido no estudo inicial (secção 5). A ideia é não abreviar todas as palavras, mas só as que dão mais poupança no texto: as palavras **frequentes e compridas**.

- Uma palavra curta, como "de" ou "que", quase não poupa letras, mesmo sendo muito usada.
- Uma palavra comprida mas rara também não compensa, porque quase nunca se usa e é só mais uma abreviatura para decorar.

O objetivo é encontrar o equilíbrio entre três coisas: **poupança** (menos letras), **memória** (poucas abreviaturas para aprender) e **ambiguidade** (nenhuma abreviatura serve para duas palavras).

A lista de palavras é a mesma dos passos anteriores: `resultados/frequencias_treino.txt`, com a contagem de cada palavra no treino.

## 2. Estratégia

**Escolher as palavras**

Para cada palavra calcula-se uma pontuação:

```
pontuação = frequência × comprimento
```

Por exemplo, "presidente" aparece 119 vezes e tem 10 letras, por isso tem 1 190 pontos. "para" aparece 744 vezes e tem 4 letras, por isso tem 2 976 pontos.

Ficam escolhidas as palavras com:
- **4 ou mais letras** (as de 1 a 3 letras quase não se podem encurtar);
- **pontuação de 100 ou mais** (por exemplo, uma palavra de 10 letras que aparece 10 vezes, ou uma de 4 letras que aparece 25 vezes).

O limiar de 100 foi escolhido depois de experimentar vários valores (ver secção 7).

**Forma da abreviatura**

A abreviatura é o **início da palavra** (prefixo), como na truncagem, porque é a forma mais fácil de reconhecer e de lembrar. Mas há duas regras novas:

- O prefixo tem pelo menos **2 letras**.
- O prefixo tem de ter pelo menos **2 letras a menos** do que a palavra. Poupar só 1 letra não compensa ter de decorar a abreviatura.

**Resolver as colisões**

As palavras são tratadas por ordem, da pontuação mais alta para a mais baixa. Para cada palavra experimenta-se o prefixo de 2 letras, depois o de 3, e assim por diante. Um prefixo só é aceite se:

1. **não for uma palavra do dicionário** (senão, ao ler, não se sabia se era a palavra ou a abreviatura);
2. **ainda não tiver sido dado** a outra palavra.

Como as palavras com mais pontuação vão primeiro, são elas que ficam com as abreviaturas mais curtas. Por exemplo, "primeira" fica com `pri` e "primeiro", que vem depois, fica com `prim`.

A diferença para a truncagem do passo 3 é que aqui o prefixo **não precisa de ser único no dicionário inteiro**. Só precisa de ser diferente das outras abreviaturas e das palavras. Por isso, "para" pode ficar `pa`, mesmo havendo "parte" ou "partido".

Se nenhum prefixo for aceite, a palavra fica **sem abreviatura**.

## 3. Criação do script

```bash
touch scripts/metodo3.sh
```

O `touch` cria o ficheiro vazio. Depois abriu-se o ficheiro no editor e escreveu-se o código.

## 4. Partes principais do código

**Trocar as letras acentuadas**

```bash
sed 's/á/A/g' $FREQ | sed 's/à/B/g' | ... | sed 's/ç/Z/g' > $PALAVRAS
```

É a mesma troca do passo 3, por causa do `cut -c`. Aqui faz-se no ficheiro inteiro (contagem e palavra), porque a contagem também vai ser precisa.

**Escolher as palavras e ordenar pela pontuação**

```bash
gawk '{
    tam=length($2)
    pont=$1*tam
    if(tam>=4){
        if(pont>=100)
            print pont, $1, $2, tam
    }
}' $PALAVRAS | sort -g -r > $ESCOLHIDAS
```

- `length($2)` dá o número de letras da palavra e `$1` é a frequência.
- `pont=$1*tam` calcula a pontuação.
- Os dois `if` deixam passar só as palavras com 4 ou mais letras e pontuação de 100 ou mais.
- Cada linha fica com a pontuação, a frequência, a palavra e o tamanho.
- `sort -g -r` ordena da pontuação mais alta para a mais baixa.

**Procurar o prefixo para cada palavra**

```bash
touch $BRUTO
while read pont freq palavra tam
do
    encontrada=0
    max=$((tam-2))
    n=2
    while [ $n -le $max ]
    do
        prefixo=$(echo $palavra | cut -c 1-$n)
        e_palavra=$(grep -c "^$prefixo$" $PALAVRAS.lista)
        ja_usado=$(grep -c "^$prefixo " $BRUTO)
        if [ $e_palavra -eq 0 ]
        then
            if [ $ja_usado -eq 0 ]
            then
                abrev=$prefixo
                encontrada=1
                n=$tam
            fi
        fi
        n=$((n+1))
    done
    if [ $encontrada -eq 1 ]
    then
        echo "$abrev $palavra $freq" >> $BRUTO
    fi
done < $ESCOLHIDAS
```

- `touch $BRUTO` cria o ficheiro onde se vão juntando as abreviaturas aceites.
- `while read ... done < $ESCOLHIDAS` lê as palavras escolhidas, já pela ordem da pontuação.
- `max=$((tam-2))` é o tamanho máximo do prefixo, para poupar pelo menos 2 letras.
- O ciclo `while [ $n -le $max ]` experimenta prefixos de 2 letras até `max`.
- `grep -c "^$prefixo$"` conta se o prefixo é uma palavra do dicionário (`^` é o início e `$` o fim da linha, por isso tem de ser a linha inteira). `$PALAVRAS.lista` tem só as palavras, uma por linha.
- `grep -c "^$prefixo "` conta se o prefixo já foi dado a outra palavra (no ficheiro `$BRUTO`, a abreviatura é o início da linha, seguida de um espaço).
- Se as duas contagens forem 0, o prefixo é aceite. `encontrada=1` guarda que se encontrou e `n=$tam` faz o ciclo parar.
- No fim, se houve abreviatura, junta-se ao `$BRUTO` com `>>` (acrescenta no fim do ficheiro, sem apagar o que lá está). Guarda-se também a frequência, para as contas do resumo.

**Escrever no formato pedido**

```bash
gawk '{print $1 "\t" $2}' $BRUTO | sed 's/A/á/g' | ... | sed 's/Z/ç/g' > $SAIDA
```

Igual ao passo 3: abreviatura, TAB, palavra, e voltam os acentos. O ficheiro fica pela ordem da pontuação, ou seja, as abreviaturas mais úteis aparecem primeiro.

**Poupança no texto de treino**

```bash
total=$(gawk '{t=t+$1*length($2)} END{print t}' $PALAVRAS)
poup=$(gawk '{p=p+$3*(length($2)-length($1))} END{print p}' $BRUTO)
echo "Letras poupadas no texto de treino: $poup ($((poup*100/total))%)"
```

- `total` soma as letras de todo o texto de treino: para cada palavra, frequência × comprimento.
- `poup` soma as letras poupadas: para cada abreviatura, frequência × (letras da palavra − letras da abreviatura).
- `$((poup*100/total))` dá a percentagem (só a parte inteira).

Nos passos anteriores contaram-se as letras poupadas no dicionário. Aqui isso não fazia sentido, porque o dicionário só tem algumas centenas de palavras. Por isso contou-se a poupança no texto, tendo em conta quantas vezes cada palavra aparece.

## 5. Como correr

```bash
chmod u+x scripts/metodo3.sh
./scripts/metodo3.sh
```

Saída obtida:

```
Palavras diferentes no treino: 12598
Palavras escolhidas (frequentes e compridas): 464
Abreviaturas geradas: 389
Abreviaturas repetidas: 0
Letras no texto de treino: 363553
Letras poupadas no texto de treino: 47379 (13%)
```

O script demora poucos segundos, porque só trata 464 palavras.

## 6. Resultados e exemplos

Das 12 598 palavras do treino, foram escolhidas **464** e **389** ficaram com abreviatura. Com estas 389 abreviaturas poupam-se **13% das letras** do texto de treino.

As abreviaturas com mais pontuação (as primeiras do ficheiro):

| Abreviatura | Palavra |
|---|---|
| pa | para |
| pre | presidente |
| ma | mais |
| ont | ontem |
| gu | guerra |
| po | portugal |
| mi | milhões |
| nac | nacional |
| ent | entre |
| int | internacional |
| ai | ainda |
| ta | também |

Palavras com mais letras poupadas:

| Abreviatura | Palavra | Letras poupadas |
|---|---|---|
| dese | desenvolvimento | 11 |
| aco | acontecimentos | 11 |
| repr | representantes | 10 |
| int | internacional | 10 |
| adm | administração | 10 |
| soli | solidariedade | 9 |

Tamanho das abreviaturas:

| Letras | Abreviaturas |
|---|---|
| 2 | 70 |
| 3 | 161 |
| 4 | 109 |
| 5 | 40 |
| 6 ou mais | 9 |

Em média, as abreviaturas têm 3,4 letras, para palavras com 7,9 letras.

**Palavras escolhidas que ficaram sem abreviatura (75)**

São sobretudo palavras de 4 letras, como "como", "pela", "este" e "pode". Numa palavra de 4 letras, a única hipótese é o prefixo de 2 letras, e muitos desses prefixos ("co", "pe", "es") aparecem no dicionário como palavras, por isso não podem ser usados. Outras, como "contrato" ou "outras", perderam todos os prefixos para palavras com mais pontuação.

Comandos usados:

```bash
# Tamanho das abreviaturas
gawk '{print length($1)}' resultados/abreviaturas_metodo3.txt | sort -g | uniq -c

# Letras poupadas em cada palavra, das que poupam mais para as que poupam menos
gawk '{print length($2)-length($1), $1, $2}' resultados/abreviaturas_metodo3.txt | sort -g -r

# Ver se "co" é uma palavra do dicionário
gawk '{print $2}' resultados/frequencias_treino.txt | grep -c "^co$"
```

## 7. Escolha do limiar (o equilíbrio)

Para escolher o limiar, correu-se o script várias vezes, trocando o valor `100` na linha `if(pont>=100)`:

| Limiar da pontuação | Palavras escolhidas | Abreviaturas | Letras poupadas no treino |
|---|---|---|---|
| 300 | 78 | 66 | 5% |
| 200 | 157 | 127 | 7% |
| 150 | 257 | 211 | 9% |
| **100** | **464** | **389** | **13%** |
| 50 | 1 196 | 999 | 18% |

Quanto mais baixo o limiar, mais se poupa, mas cada vez menos por cada abreviatura nova:

- De 300 para 100, juntam-se cerca de 320 abreviaturas e ganham-se 8 pontos percentuais.
- De 100 para 50, juntam-se cerca de 600 abreviaturas e ganham-se só 5 pontos percentuais.

Escolheu-se **100** porque fica perto das 400 abreviaturas, um número que ainda se consegue aprender, e porque a partir daí cada abreviatura nova poupa pouco.

## 8. Análise das colisões

O script dá **0 abreviaturas repetidas**. Cada prefixo só é aceite se ainda não tiver sido dado a outra palavra, por isso duas palavras nunca ficam com a mesma abreviatura.

Também nenhuma abreviatura é igual a uma palavra do dicionário. Isto foi confirmado juntando num ficheiro as abreviaturas e as palavras, e contando as linhas que aparecem mais de uma vez:

```bash
gawk '{print $1}' resultados/abreviaturas_metodo3.txt > juntas.txt
gawk '{print $2}' resultados/frequencias_treino.txt >> juntas.txt
sort juntas.txt | uniq -c | gawk '$1>1' | wc -l
rm juntas.txt
```

Como as abreviaturas não se repetem entre si e as palavras também não, uma linha que aparece 2 vezes só pode ser uma abreviatura igual a uma palavra. O resultado é 0.

Assim, o texto abreviado lê-se sem dúvidas, como na truncagem.

## 9. Comparação com a contração e a truncagem

| | Contração | Truncagem | Método 3 |
|---|---|---|---|
| Abreviaturas no dicionário | 12 578 | 12 598 (6 505 mais curtas) | 389 |
| Abreviaturas repetidas | 1 937 | 0 | 0 |
| Abreviaturas iguais a outra palavra | 56 | 0 | 0 |
| Tamanho médio (das abreviaturas mais curtas do que a palavra) | 4,3 letras | 5,8 letras | 3,4 letras |

Na contração, a contagem das abreviaturas iguais a outra palavra fez-se da mesma forma, só com as abreviaturas mais curtas do que a palavra (por exemplo, `dr`, `tv` e `psd` são abreviaturas e também palavras do corpus).

O método 3 tem um dicionário mais de 30 vezes mais pequeno do que os outros dois, sem colisões, e com abreviaturas curtas, que lembram o início da palavra.

A comparação da poupança, com o texto de teste e para os três métodos da mesma forma, fica para a simulação.

## 10. Vantagens e limitações

**Vantagens**
- Poucas abreviaturas para aprender (389), todas de palavras que se usam muito.
- Nenhuma colisão e nenhuma abreviatura igual a uma palavra.
- As abreviaturas são curtas (3,4 letras em média) e são o início da palavra, por isso são fáceis de reconhecer.
- O limiar pode ser mudado facilmente, para ter mais poupança ou menos abreviaturas.
- O script é rápido (poucos segundos).

**Limitações**
- Não abrevia as palavras curtas e muito usadas ("de", "que", "não"), que são grande parte do texto. Por isso a poupança fica abaixo da contração.
- Algumas palavras muito frequentes ficaram sem abreviatura ("como", "pela", "sobre"), porque os prefixos de 2 letras são palavras do dicionário.
- Nas famílias de palavras, as abreviaturas parecem-se muito e podem confundir: `po` (portugal), `port` (portuguesa), `portu` (português), `portug` (portugueses). A mais comprida não diz qual é a forma da palavra.
- O dicionário tem algumas "palavras" estranhas que vêm do corpus (como "co" ou "pe"), que bloqueiam prefixos úteis.
- O limiar de 100 foi escolhido olhando para os números do treino. Noutro texto, o melhor valor pode ser outro.

## 11. Melhorias possíveis

- **Segunda forma para as palavras sem abreviatura**: quando nenhum prefixo serve, usar a primeira letra e as consoantes (como na contração), por exemplo "como" → `cm` e "pela" → `pl`.
- **Abreviaturas próprias para as famílias de palavras**: usar a mesma base com uma marca no fim, por exemplo `pt` (português), `pta` (portuguesa), `pts` (portugueses).
- **Abreviar também algumas palavras de 3 letras muito usadas**, como "não" → `n` ou "que" → `q`, que são abreviaturas já conhecidas das mensagens.
- **Limpar o dicionário** das palavras que vêm de erros ou cortes no corpus, para libertar prefixos curtos.