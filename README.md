# abreviaturas-eugenio

Geração e avaliação de dicionários de abreviaturas (contração, truncagem e método próprio) a partir de um corpus em português, para o sistema Eugénio. Trabalho de Sistemas Operativos, com scripts Linux.

## Objetivo

Criar dicionários de abreviaturas que ajudem quem usa o Eugénio a escrever mais depressa, e ver qual dos métodos poupa mais teclas.

## Métodos

O docente pediu três abordagens: duas dadas no enunciado (contração e truncagem) e uma terceira à escolha do aluno, o método próprio.

- **Contração:** tiram-se as vogais do meio da palavra (ex.: "sstm" para "sistema").
- **Truncagem:** fica-se só com o início da palavra (ex.: "prof" para "professor").
- **Método próprio:** escolhido por mim, explicado na secção seguinte.

## Método próprio: frequência × comprimento

Neste método só se abreviam as palavras que aparecem muitas vezes no corpus e que são compridas, porque é nelas que se poupam mais teclas.

A ideia é encontrar um equilíbrio entre três coisas:

- **Poupança:** abreviar palavras longas e frequentes poupa mais teclas.
- **Memória:** um dicionário mais pequeno é mais fácil de decorar.
- **Ambiguidade:** com menos abreviaturas há menos risco de duas palavras ficarem com a mesma abreviatura. Quando isso acontecer (colisão), o problema é resolvido na implementação.

## Organização do repositório

- `dados/` – corpus de texto usado (`corpus.txt`)
- `docs/` – documentação e estudo inicial (`estudo_inicial.md`)
- `scripts/` – scripts Linux (bash) que geram e avaliam os dicionários
- `resultados/` – dicionários e resultados gerados pelos scripts

## Como usar

Os scripts correm num terminal Linux (por exemplo no GitHub Codespaces). As instruções de cada script vão ser acrescentadas à medida que forem criados.

## Autor

Trabalho individual da Licenciatura, unidade curricular de Sistemas Operativos.