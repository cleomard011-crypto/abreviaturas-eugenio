#!/bin/bash
# =====================================================================
# Script: truncagem.sh
# Objetivo: gerar abreviaturas por TRUNCAGEM, ou seja, usando o
#   início (prefixo) de cada palavra (ex.: ontem -> ont).
#   O prefixo é o mais curto que só essa palavra tem, para que a
#   abreviatura não sirva para duas palavras diferentes.
# Entrada: resultados/frequencias_treino.txt (criado no passo 2)
# Saída:   resultados/abreviaturas_truncagem.txt
#   Formato: abreviatura<TAB>palavra
# Regra: se nenhum prefixo mais curto for só da palavra (ex.: "de",
#   que é o início de "depois"), a abreviatura fica a palavra inteira.
# =====================================================================

FREQ=resultados/frequencias_treino.txt
PALAVRAS=resultados/truncagem_palavras.txt
BRUTO=resultados/truncagem_bruto.txt
SAIDA=resultados/abreviaturas_truncagem.txt

if [ -f $FREQ ]
then
    # 1. Lista das palavras, com as letras acentuadas trocadas por
    #    maiúsculas (o cut -c conta bytes e partia as letras com acento)
    gawk '{print $2}' $FREQ | sed 's/á/A/g' | sed 's/à/B/g' | sed 's/â/C/g' |
        sed 's/ã/D/g' | sed 's/é/E/g' | sed 's/ê/F/g' | sed 's/í/I/g' |
        sed 's/ó/O/g' | sed 's/ô/P/g' | sed 's/õ/Q/g' | sed 's/ú/U/g' |
        sed 's/ç/Z/g' > $PALAVRAS

    # 2. Para cada palavra, procurar o prefixo mais curto que só ela tem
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

    # 3. Voltar a pôr os acentos e escrever no formato pedido
    gawk '{print $1 "\t" $2}' $BRUTO | sed 's/A/á/g' | sed 's/B/à/g' |
        sed 's/C/â/g' | sed 's/D/ã/g' | sed 's/E/é/g' | sed 's/F/ê/g' |
        sed 's/I/í/g' | sed 's/O/ó/g' | sed 's/P/ô/g' | sed 's/Q/õ/g' |
        sed 's/U/ú/g' | sed 's/Z/ç/g' > $SAIDA
    rm $PALAVRAS $BRUTO

    echo "Palavras diferentes no treino: $(wc -l < $FREQ)"
    echo "Abreviaturas geradas: $(wc -l < $SAIDA)"
    echo "Abreviaturas mais curtas do que a palavra: $(gawk 'length($1) < length($2)' $SAIDA | wc -l)"
    echo "Abreviaturas repetidas: $(gawk '{print $1}' $SAIDA | sort | uniq -c | gawk '$1>1' | wc -l)"
else
    echo "O ficheiro $FREQ não existe. Corra primeiro o passo 2."
fi
