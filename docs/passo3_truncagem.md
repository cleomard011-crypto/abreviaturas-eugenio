# Passo 3 – Abordagem 2: Truncagem

## 1. O que é

Na truncagem, a abreviatura é o **início da palavra** (um prefixo). Por exemplo, "ontem" passa a `ont`.

O enunciado (secção 4.5) pede abreviaturas "tão curtas quanto possível sem comprometer a distinção entre diferentes palavras". Por isso, para cada palavra procura-se o **prefixo mais curto que nenhuma outra palavra do dicionário tem**.

A lista de palavras é a mesma do passo 2: `resultados/frequencias_treino.txt`, criada a partir do treino.

## 2. Estratégia

Seguiu-se o enunciado à letra. Para cada palavra:

1. Experimenta-se o prefixo de 1 letra, depois o de 2, o de 3, e assim por diante.
2. Para cada prefixo, conta-se quantas palavras do dicionário começam por ele.
3. O primeiro prefixo que só aparece em **uma** palavra (a própria) é a abreviatura.
4. Se nenhum prefixo mais curto do que a palavra for só dela, a abreviatura fica a **palavra inteira**.

O caso 4 acontece quando a palavra é o início de outra. Por exemplo, "de" é o início de "depois", "desde", "devido"... Qualquer prefixo de "de" ("d" ou "de") serve também para essas palavras, por isso "de" não pode ser encurtada sem perder a distinção.

Decidiu-se escrever também estas palavras no ficheiro (com a abreviatura igual à palavra), para o dicionário ficar com todas as palavras do treino. Assim é fácil ver quantas ficaram sem redução.

Com esta regra, cada abreviatura serve só para uma palavra: **não há colisões**, ao contrário da contração.

## 3. Criação do script

```bash
touch scripts/truncagem.sh
```

O `touch` cria o ficheiro vazio do script. Depois abriu-se o ficheiro no editor e escreveu-se o código. A pasta `resultados` já existia do passo 2.

## 4. Partes principais do código

**Preparar a lista de palavras**

```bash
gawk '{print $2}' $FREQ | sed 's/á/A/g' | sed 's/à/B/g' | ... | sed 's/ç/Z/g' > $PALAVRAS
```

- `gawk '{print $2}'` fica só com a palavra (sem o número).
- Cada `sed` troca uma letra acentuada por uma letra maiúscula (á por A, ç por Z, etc.).

Esta troca foi precisa porque o `cut -c`, usado a seguir para tirar o prefixo, conta **bytes** e não letras. As letras com acento ocupam 2 bytes, e o `cut` cortava-as ao meio. Por exemplo, `echo "ação" | cut -c 1-2` não dá "aç", dá um "a" seguido de um carácter estragado. Como as palavras estão todas em minúsculas, as maiúsculas ficam livres para fazer esta troca, e no fim volta-se a pôr os acentos.

**Procurar o prefixo mais curto que só a palavra tem**

```bash
gawk '{print $1, length($1)}' $PALAVRAS | while read palavra tam
do
    abrev=$palavra
    n=1
    while [ $n -lt $tam ]
    do
        prefixo=$(echo $palavra | cut -c 1-$n)
        quantas=$(grep -c "^$prefixo" $PALAVRAS)
        if [ $quantas -eq 1 ]
        then
            abrev=$prefixo
            n=$tam
        else
            n=$((n+1))
        fi
    done
    echo "$abrev $palavra"
done > $BRUTO
```

- `gawk '{print $1, length($1)}'` escreve cada palavra e o seu número de letras.
- `while read palavra tam` lê as palavras uma a uma, com o tamanho.
- `abrev=$palavra`: à partida, a abreviatura é a palavra inteira (caso 4 da estratégia).
- O `while [ $n -lt $tam ]` experimenta prefixos de 1 letra até ao tamanho da palavra menos 1.
- `cut -c 1-$n` tira as primeiras `n` letras da palavra.
- `grep -c "^$prefixo"` conta quantas palavras do dicionário começam por esse prefixo (o `^` quer dizer "início da linha").
- Se só há uma (`-eq 1`), encontrou-se a abreviatura. Põe-se `n=$tam` para o ciclo parar.
- Se não, `n=$((n+1))` passa ao prefixo com mais uma letra.

**Voltar a pôr os acentos e escrever no formato pedido**

```bash
gawk '{print $1 "\t" $2}' $BRUTO | sed 's/A/á/g' | ... | sed 's/Z/ç/g' > $SAIDA
```

Escreve no formato abreviatura, TAB, palavra, e desfaz a troca das letras acentuadas.

**Contagens no fim**

```bash
gawk 'length($1) < length($2)' $SAIDA | wc -l
```

Conta as abreviaturas que são mesmo mais curtas do que a palavra. A contagem das abreviaturas repetidas é igual à do passo 2.

## 5. Como correr

```bash
chmod u+x scripts/truncagem.sh
./scripts/truncagem.sh
```

Saída obtida:

```
Palavras diferentes no treino: 12598
Abreviaturas geradas: 12598
Abreviaturas mais curtas do que a palavra: 6505
Abreviaturas repetidas: 0
```

O script demora alguns minutos (cerca de 5), porque para cada palavra pode experimentar vários prefixos, e cada experiência percorre o dicionário com o `grep`.

## 6. Resultados e exemplos

Das 12 598 palavras, **6 505 (52%) ficaram com uma abreviatura mais curta**. As outras 6 093 ficaram iguais à palavra.

Palavras frequentes que ficaram mais curtas:

| Abreviatura | Palavra |
|---|---|
| nã | não |
| ont | ontem |
| ain | ainda |
| tamb | também |
| hoj | hoje |
| apen | apenas |
| quand | quando |

Palavras compridas com muita poupança:

| Abreviatura | Palavra |
|---|---|
| fev | fevereiro |
| solida | solidariedade |
| provav | provavelmente |
| afeg | afeganistão |
| motoci | motociclismo |

Palavras que ficaram iguais (não se podem encurtar):

| Palavra | Porque é o início de... |
|---|---|
| de | depois, desde, ... |
| que | quem, quer, ... |
| para | parar, paralelo, ... |
| sistema | sistemas |
| professor | professores |
| casa | casas, casal, ... |

Tamanho das abreviaturas que ficaram mais curtas:

| Letras | Abreviaturas |
|---|---|
| 1 | 1 |
| 2 | 116 |
| 3 | 545 |
| 4 | 1 412 |
| 5 | 1 312 |
| 6 | 932 |
| 7 ou mais | 2 187 |

Em média, estas abreviaturas têm 5,8 letras, para palavras com 8,5 letras.

Comandos usados:

```bash
# Palavras que não ficaram mais curtas
gawk '$1==$2' resultados/abreviaturas_truncagem.txt | wc -l

# Tamanho das abreviaturas mais curtas do que a palavra
gawk 'length($1)<length($2){print length($1)}' resultados/abreviaturas_truncagem.txt | sort -g | uniq -c

# Quantas letras se poupam em cada palavra
gawk '{print length($2)-length($1)}' resultados/abreviaturas_truncagem.txt | sort -g | uniq -c
```

## 7. Análise das colisões e da poupança

**Colisões**

A contagem do script dá **0 abreviaturas repetidas**. É o resultado esperado: a regra só aceita um prefixo se nenhuma outra palavra começar por ele, por isso duas palavras nunca podem ficar com a mesma abreviatura. Também não há abreviaturas iguais a outra palavra do dicionário.

**O problema desta abordagem é outro: poupa pouco.**

- 6 093 palavras (48%) não ficam mais curtas.
- Das que ficam, 2 200 poupam só 1 letra (por exemplo, `comunicaçã` para "comunicação").
- Das 100 palavras mais frequentes, só 14 ficam mais curtas.

A causa principal são as **famílias de palavras**: singular e plural ("sistema" e "sistemas"), masculino e feminino, palavras derivadas ("casa", "casal", "casamento"). A palavra mais curta da família é sempre o início da mais comprida, e por isso nunca pode ser abreviada. E as palavras compridas da família só se distinguem nas últimas letras.

## 8. Comparação com a contração

Para comparar, contaram-se as letras de todas as palavras do dicionário e as letras de todas as abreviaturas:

```bash
gawk '{a+=length($1); p+=length($2)} END{print (p-a)/p}' resultados/abreviaturas_truncagem.txt
```

- `a` soma as letras das abreviaturas e `p` soma as letras das palavras.
- `(p-a)/p` é a parte das letras que se poupa.

O mesmo comando foi corrido com `abreviaturas_contracao.txt`. Para as palavras mais usadas, contou-se quantas das 100 primeiras linhas ficam mais curtas:

```bash
head -100 resultados/abreviaturas_truncagem.txt | gawk 'length($1)<length($2)' | wc -l
```

| | Contração | Truncagem |
|---|---|---|
| Palavras com abreviatura mais curta | 12 486 (99%) | 6 505 (52%) |
| Das 100 palavras mais frequentes | 99 | 14 |
| Abreviaturas repetidas | 1 937 | 0 |
| Letras poupadas no dicionário | 45% | 18% |

As duas abordagens ficam em extremos opostos:

- A **contração** poupa muito, mas quase metade das abreviaturas é ambígua.
- A **truncagem** nunca é ambígua, mas poupa pouco, sobretudo nas palavras mais usadas.

Estes valores são calculados no dicionário do treino, sem contar quantas vezes cada palavra aparece. A comparação final, com o texto de teste, fica para a simulação.

## 9. Vantagens e limitações

**Vantagens**
- Cada abreviatura serve só para uma palavra, por isso o texto abreviado lê-se sem dúvidas.
- A abreviatura é o início da palavra, por isso é fácil de reconhecer e de lembrar (`ont` lembra logo "ontem").
- É totalmente automática.

**Limitações**
- Quase metade das palavras não fica mais curta, incluindo quase todas as mais frequentes ("de", "que", "para").
- Muitas abreviaturas poupam só 1 ou 2 letras, e não vale a pena aprendê-las.
- O resultado depende muito do dicionário: basta aparecer no treino uma palavra nova da mesma família (por exemplo, "sistemas") para "sistema" perder a abreviatura.
- O script é lento (alguns minutos), porque trata uma palavra e um prefixo de cada vez.

## 10. Melhorias possíveis

Não foram aplicadas, para seguir o enunciado à letra:

- **Distinguir só as abreviaturas, e não os prefixos**: a regra usada exige que nenhuma outra palavra comece pelo prefixo. Bastaria exigir que a abreviatura não seja igual a outra abreviatura nem a outra palavra. Dando prioridade às palavras mais frequentes, "para" podia ficar `pa`, por exemplo. Num teste rápido, as letras poupadas no dicionário passaram de 18% para cerca de 35%, sempre sem colisões. A desvantagem é que é preciso decidir que palavra fica com cada prefixo.
- **Abreviar só as palavras em que se poupam pelo menos 2 letras**, para o dicionário ter menos abreviaturas para aprender.
- **Juntar truncagem e contração**: usar o prefixo e apagar as vogais do resto da palavra, para as palavras compridas ficarem mais curtas.