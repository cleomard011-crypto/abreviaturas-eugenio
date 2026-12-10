# Passo 2 – Abordagem 1: Contração

## 1. O que é

Na contração, a abreviatura obtém-se **apagando as vogais da palavra**, como pede o enunciado (secção 4.4). Por exemplo, "sistema" passa a `sstm`.

O dicionário é criado a partir de `dados/treino.txt`, obtido no passo 1.

## 2. Estratégia

Seguiu-se o enunciado à letra: só se apagam as vogais. As melhorias pensadas ficam para a secção 9.

1. Tirar do treino todas as palavras, uma por linha, em minúsculas e sem pontuação.
2. Contar quantas vezes aparece cada palavra e ordenar da mais frequente para a menos frequente.
3. Apagar as vogais de cada palavra.
4. Retirar só as abreviaturas que ficam **vazias** (palavras feitas só de vogais, como "a", "é" ou "o"). Não é uma adaptação do enunciado: não se pode escrever uma abreviatura sem letras.

## 3. Criação do script

```bash
mkdir resultados
touch scripts/contracao.sh
```

O `mkdir` cria a pasta onde ficam os resultados. O `touch` cria o ficheiro vazio do script. Depois abriu-se o ficheiro no editor e escreveu-se o código.

## 4. Partes principais do código

**Tirar as palavras e contar a frequência**

```bash
gawk '{print tolower($0)}' $TREINO | sed 's/[^a-záàâãéêíóôõúç]/ /g' | tr ' ' '\n' | grep -v '^$' | sort | uniq -c | sort -g -r > $FREQ
```

- `gawk '{print tolower($0)}'` passa todo o texto para minúsculas (também as letras com acento).
- `sed 's/[^a-záàâãéêíóôõúç]/ /g'` troca por um espaço tudo o que não é letra (pontuação, números, aspas).
- `tr ' ' '\n'` troca os espaços por mudanças de linha, e assim fica uma palavra por linha.
- `grep -v '^$'` apaga as linhas vazias.
- `sort | uniq -c` junta as palavras iguais e conta quantas vezes aparece cada uma.
- `sort -g -r` ordena pelo número, do maior para o menor.

O resultado fica em `resultados/frequencias_treino.txt` e vai servir também para os próximos métodos.

**Apagar as vogais**

```bash
gawk '{print $2}' $FREQ | while read palavra
do
    abrev=$(echo $palavra | sed 's/[aeiouáàâãéêíóôõú]//g')
    echo "$abrev $palavra"
done > $BRUTO
```

- `gawk '{print $2}'` fica só com a palavra (a 2.ª coluna, sem o número).
- `while read palavra` lê as palavras uma a uma.
- `sed 's/[aeiouáàâãéêíóôõú]//g'` apaga todas as vogais, com e sem acento.

Usou-se `sed` e não `tr -d` porque o `tr` não trata bem as letras com acento: estragava letras como o "ç".

**Retirar as vazias e escrever no formato pedido**

```bash
gawk 'NF==2 {print $1 "\t" $2}' $BRUTO > $SAIDA
```

- `NF==2`: a linha tem abreviatura e palavra. Se a abreviatura ficou vazia, só há 1 campo e a linha não é escrita.
- `print $1 "\t" $2` escreve no formato pedido: abreviatura, TAB, palavra.

**Contar as abreviaturas repetidas**

```bash
gawk '{print $1}' $SAIDA | sort | uniq -c | gawk '$1>1' | wc -l
```

Junta as abreviaturas iguais, conta-as, fica com as que aparecem mais do que uma vez e conta quantas são.

## 5. Como correr

```bash
chmod u+x scripts/contracao.sh
./scripts/contracao.sh
```

Saída obtida:

```
Palavras diferentes no treino: 12598
Abreviaturas geradas: 12578
Abreviaturas repetidas: 1937
```

O script demora cerca de meio minuto, porque trata uma palavra de cada vez.

## 6. Resultados e exemplos

Das 12 598 palavras diferentes do treino, 12 578 ficaram com abreviatura. As 20 que faltam (12 598 − 12 578 = 20) são palavras feitas só de vogais, como "a", "o", "e", "é", "ao", "ou", "eu" e "aí". Aparecem também alguns números romanos ("ii", "iii"). Para as encontrar, usou-se este comando:

```bash
gawk '{print $2}' resultados/frequencias_treino.txt | grep -v '[^aeiouáàâãéêíóôõú]'
```

- `gawk '{print $2}'` fica só com a palavra.
- `grep -v '[^aeiouáàâãéêíóôõú]'` apaga as palavras que têm alguma letra que não é vogal. Assim, ficam só as que são feitas apenas de vogais.

As palavras mais frequentes:

| Abreviatura | Palavra |
|---|---|
| d | de |
| q | que |
| m | em |
| pr | para |
| cm | com |

Palavras mais compridas:

| Abreviatura | Palavra |
|---|---|
| sstm | sistema |
| prfssr | professor |
| cmncç | comunicação |

## 7. Análise das colisões

Uma **colisão** acontece quando a mesma abreviatura serve para palavras diferentes. Logo nas primeiras linhas do ficheiro se vê o problema: `d` aparece para "de", "do" e "da".

Para estudar isto, usaram-se estes comandos:

```bash
# As 10 abreviaturas com mais palavras diferentes
gawk '{print $1}' resultados/abreviaturas_contracao.txt | sort | uniq -c | sort -g -r | head -10

# Quantas palavras estão envolvidas em colisões
gawk '{print $1}' resultados/abreviaturas_contracao.txt | sort | uniq -c | gawk '$1>1{soma=soma+$1} END{print soma}'

# Ver todas as palavras de uma abreviatura
gawk '$1=="cs"' resultados/abreviaturas_contracao.txt

# Colisões por tamanho da abreviatura
gawk '{print $1}' resultados/abreviaturas_contracao.txt | sort | uniq -c | gawk '$1>1{print length($2)}' | sort -g | uniq -c
```

**Quantas são**

- 1 937 abreviaturas servem para mais do que uma palavra.
- Essas abreviaturas cobrem **6 141 palavras**.
- O dicionário tem 12 578 abreviaturas, por isso 6 141 / 12 578 = 0,49. Ou seja, quase metade das palavras (**49%**) tem uma abreviatura partilhada com outra palavra.

**As piores**

| Abreviatura | N.º de palavras |
|---|---|
| s | 29 |
| pr | 26 |
| v | 24 |
| r | 24 |
| m | 22 |
| ls | 22 |
| l | 22 |
| d | 22 |
| mr | 21 |
| rs | 20 |

**Exemplos**

- `cs`: caso, casa, causa, coisa, ocasião, acaso, céus... (17 palavras)
- `m`: em, um, uma, meio, mãe, mão, meu, maio... (22 palavras)

**Por tamanho**

| Letras da abreviatura | Abreviaturas repetidas |
|---|---|
| 1 | 21 |
| 2 | 205 |
| 3 | 581 |
| 4 | 587 |
| 5 | 336 |
| 6 | 148 |
| 7 | 44 |
| 8 | 14 |
| 9 | 1 |

A maior parte das colisões está nas abreviaturas de 2 a 5 letras. Com 7 ou mais letras quase não há colisões, porque as palavras compridas, mesmo sem vogais, ficam diferentes umas das outras. Conclusão: **quanto mais curta a abreviatura, maior o risco de colisão**.

**O que isto quer dizer**

Se quem escreve usar `cs`, não se sabe se quer dizer "casa", "caso" ou "coisa". Na simulação da escrita, a contração pura pode parecer poupar muito, porque quase todas as palavras ficam abreviadas. Mas é uma poupança enganadora: o texto abreviado deixa de se poder ler sem dúvidas.

## 8. Vantagens e limitações

**Vantagens**
- A regra é muito simples e igual para todas as palavras, por isso é fácil de aprender.
- Nas palavras compridas poupa muitas letras ("comunicação" tem 11 letras e `cmncç` tem 5).
- É totalmente automática.

**Limitações**
- Quase metade das palavras tem colisões, e por isso a abreviatura não identifica uma só palavra.
- Quando a palavra começa por vogal, a primeira letra desaparece ("ontem" fica `ntm`), e fica mais difícil reconhecer a palavra.
- Nas palavras curtas poupa-se pouco, e as abreviaturas de uma letra (`d`, `m`, `s`) servem para muitas palavras.
- Algumas abreviaturas continuam compridas e difíceis de ler (`prfssr`).

## 9. Melhorias possíveis

Ao analisar os resultados, pensou-se em formas de resolver as colisões. Não foram aplicadas, para seguir o enunciado à letra:

- **Ficar com a palavra mais frequente**: em cada colisão, a abreviatura fica só para a palavra que aparece mais vezes. Poupa mais teclas no total, mas as outras palavras ficam sem abreviatura (por exemplo, "caso" perdia para "casa").
- **Diferenciar as palavras que colidem**: juntar um número ou uma letra (`cs` para casa, `cs2` para caso). Assim nenhuma palavra fica de fora, mas a regra deixa de ser só "tirar as vogais".
- **Mostrar várias opções**, como nos teclados de telemóvel: ao escrever `cs`, aparecem "casa", "caso" e "coisa" para escolher. Isto já é predição de palavras, que o Eugénio já faz, e não cabe no formato pedido (uma abreviatura para uma palavra). Mas juntar abreviaturas e predição pode ser uma boa ideia para o futuro.