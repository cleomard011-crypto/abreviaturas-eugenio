# Passo 1 – Divisão do corpus em treino e teste

## 1. Para que serve

Para avaliar os dicionários de abreviaturas de forma justa, o corpus foi dividido em duas partes:

- **Treino (80%)**: texto usado para criar os dicionários.
- **Teste (20%)**: texto que os dicionários nunca viram, usado para medir a poupança de teclas.

É como num exame: se as perguntas forem as mesmas dos exercícios, a nota só mostra que se decorou. Com um teste separado, o resultado mostra como os dicionários se portam com texto novo.

## 2. Reconhecimento do corpus

Antes de dividir, foi preciso conhecer o ficheiro. Para isso contámos as linhas, as palavras e os parágrafos.

```bash
# Contar as linhas do corpus
wc -l dados/corpus.txt

# Contar as palavras do corpus
wc -w dados/corpus.txt

# Contar os parágrafos (blocos de texto separados por linhas em branco)
tr -d '\r' < dados/corpus.txt | gawk 'NF==0{vazia=1} NF>0{if(vazia==1 || NR==1){p++; vazia=0}} END{print p}'
```

- `wc -l` conta as linhas e `wc -w` conta as palavras.
- `tr -d '\r'` apaga os fins de linha do Windows, que o ficheiro trazia.
- No `gawk`, `NF` é o número de palavras de uma linha. Quando `NF` é 0, a linha está vazia. Uma linha com texto que vem logo a seguir a uma linha vazia é o início de um parágrafo novo, e por isso soma-se 1 ao contador `p`. No fim (`END`) mostra-se o total.

Resultados:

| O que se contou | Nº Total |
|-----------------|----------|
|     Linhas      |  9 999   |
|    Palavras     |  91 968  |
|   Parágrafos    |  1 320   |

Ao abrir o ficheiro vimos também que **as linhas estão cortadas a meio das frases**. Por isso não fazia sentido dividir por linhas, porque uma frase ficava metade no treino e metade no teste. A unidade certa é o **parágrafo**.

## 3. Método: 1 parágrafo em cada 5

Como queremos 80% para treino e 20% para teste, e 20% é 1 em cada 5, os parágrafos são contados em grupos de 5 (1, 2, 3, 4, 5, 1, 2, ...):

- o 5.º parágrafo de cada grupo vai para o teste (1 em 5 = 20%);
- os parágrafos 1 a 4 vão para o treino (4 em 5 = 80%).

Com 1 320 parágrafos, 1 em cada 5 dá 264 parágrafos para teste e 1 056 para treino.

### Porque não é aleatório

O enunciado pede uma divisão **reproduzível**, ou seja, que dê sempre o mesmo resultado. Se a divisão fosse aleatória a cada vez, os dicionários e as percentagens de poupança mudavam sempre, não se podiam repetir os resultados e os três métodos não seriam comparados com o mesmo teste.

### Porque não os últimos 20%

O fim do corpus pode falar de temas diferentes do resto. Escolher 1 parágrafo em cada 5 espalha o teste por todo o corpus, por isso o teste fica parecido com o treino.

## 4. Criação do script

O script foi criado na pasta `scripts/`. Pode criar-se o ficheiro vazio no terminal com:

```bash
touch scripts/dividir_treino_teste.sh
```

Depois abriu-se o ficheiro no editor e escreveu-se o código.

## 5. Partes principais do código

O script completo está em `scripts/dividir_treino_teste.sh`. Aqui estão as partes mais importantes.

**Verificar se o corpus existe**

```bash
if [ -f $CORPUS ]
```

`-f` testa se o ficheiro existe. Se não existir, o script mostra um aviso e não faz nada.

**Limpar o texto e enviá-lo ao gawk**

```bash
tr -d '\r' < $CORPUS | gawk '...' > $TESTE
```

O `tr -d '\r'` apaga os fins de linha do Windows. O `|` (pipe) envia o texto limpo para o `gawk`, e o `>` guarda o resultado no ficheiro de teste.

**Contar os parágrafos de 1 a 5**

```bash
if(NF==0)
    vazia=1
if(NF>0){
    if(vazia==1){
        grupo++
        if(grupo>5)
            grupo=1
        vazia=0
    }
}
```

`NF` é o número de palavras da linha. Uma linha vazia (`NF==0`) marca o fim de um parágrafo. Quando aparece texto depois dela, começa um parágrafo novo, e a variável `grupo` avança uma posição. Depois do 5 volta ao 1.

**Escolher o destino de cada parágrafo**

```bash
grupo==5{print}     # vai para o teste
grupo!=5{print}     # vai para o treino
```

O mesmo programa corre duas vezes. Na primeira só escreve os parágrafos na posição 5 (teste). Na segunda escreve todos os outros (treino). `!=` quer dizer "diferente de".

**Resumo no fim**

```bash
treino=$(wc -w < $TREINO)
echo "Palavras no treino: $treino ($((treino*100/total))%)"
```

`wc -w` conta as palavras, `$( )` guarda o resultado numa variável e `$(( ))` faz a conta da percentagem.

## 6. Como correr

```bash
# Instalar o gawk (só é preciso uma vez, o Codespace não o trazia)
sudo apt-get update && sudo apt-get install -y gawk

# Dar permissão de execução ao script
chmod u+x scripts/dividir_treino_teste.sh

# Correr o script (na pasta principal do repositório)
./scripts/dividir_treino_teste.sh
```

- `chmod u+x` dá ao dono do ficheiro permissão para o executar.
- `./` diz ao terminal para correr o script a partir da pasta atual.

Saída obtida:

```
Palavras no corpus: 91968
Palavras no treino: 73223 (79%)
Palavras no teste:  18745 (20%)
```

O script cria dois ficheiros novos: `dados/treino.txt` e `dados/teste.txt`.

## 7. Resultados

|           Ficheiro          | Palavras | Percentagem |
|-----------------------------|----------|-------------|
| Corpus (`dados/corpus.txt`) |  91 968  |     100%    |
| Treino (`dados/treino.txt`) |  73 223  |    79,6%    |
|  Teste (`dados/teste.txt`)  |  18 745  |    20,4%    |

O script mostra 79% e 20%, e não 80% e 20%, por duas razões:

1. O `$(( ))` só trabalha com números inteiros e corta as casas decimais, sem arredondar (79,6 fica 79). Por isso 79 + 20 dá 99.
2. A divisão é exata em parágrafos (4 em 5), mas os parágrafos têm tamanhos diferentes. Em palavras fica muito perto de 80/20, mas não exato.

## 8. Limitações

- Não foi feita revisão ortográfica do corpus. O texto foi usado como foi dado. Os possíveis erros aparecem tanto no treino como no teste, por isso não prejudicam a comparação entre métodos.
- A divisão é controlada para se poder medir e comparar. Na vida real, quem usa o Eugénio escreve textos novos e imprevisíveis, por isso os resultados do teste são uma estimativa e não uma garantia.