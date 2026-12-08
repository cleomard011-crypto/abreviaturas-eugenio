#!/bin/bash
# =====================================================================
# Script: contracao.sh
# Objetivo: gerar abreviaturas por CONTRAÇÃO, ou seja, apagando as
#   vogais de cada palavra (ex.: sistema -> sstm), como pede o enunciado.
# Entrada: dados/treino.txt
# Saída:   resultados/abreviaturas_contracao.txt
#   Formato: abreviatura<TAB>palavra
# Regra: só se retiram as abreviaturas vazias (palavras só de vogais).
#   As colisões (mesma abreviatura para palavras diferentes) ficam,
#   e são contadas no fim.
# =====================================================================

TREINO=dados/treino.txt
FREQ=resultados/frequencias_treino.txt
BRUTO=resultados/contracao_bruto.txt
SAIDA=resultados/abreviaturas_contracao.txt

if [ -f $TREINO ]
then
    # 1. Palavras do treino, uma por linha, em minúsculas e sem
    #    pontuação, contadas e ordenadas da mais para a menos frequente
    gawk '{print tolower($0)}' $TREINO | sed 's/[^a-záàâãéêíóôõúç]/ /g' | tr ' ' '\n' | grep -v '^$' | sort | uniq -c | sort -g -r > $FREQ

    # 2. Apagar as vogais de cada palavra
    gawk '{print $2}' $FREQ | while read palavra
    do
        abrev=$(echo $palavra | sed 's/[aeiouáàâãéêíóôõú]//g')
        echo "$abrev $palavra"
    done > $BRUTO

    # 3. Ficar só com abreviaturas não vazias (NF==2)
    gawk 'NF==2 {print $1 "\t" $2}' $BRUTO > $SAIDA
    rm $BRUTO

    echo "Palavras diferentes no treino: $(wc -l < $FREQ)"
    echo "Abreviaturas geradas: $(wc -l < $SAIDA)"
    # Abreviaturas que servem para mais do que uma palavra (colisões)
    echo "Abreviaturas repetidas: $(gawk '{print $1}' $SAIDA | sort | uniq -c | gawk '$1>1' | wc -l)"
else
    echo "O ficheiro $TREINO não existe. Corra primeiro o passo 1."
fi