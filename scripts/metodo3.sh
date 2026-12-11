#!/bin/bash
# =====================================================================
# Script: metodo3.sh
# Objetivo: método próprio. Só se abreviam as palavras FREQUENTES e
#   COMPRIDAS, porque são as que poupam mais letras no texto.
#   Pontuação de cada palavra = frequência x comprimento.
#   Ficam as palavras com 4 ou mais letras e pontuação de 100 ou mais.
# Forma da abreviatura: o início da palavra (prefixo), com pelo menos
#   2 letras e pelo menos 2 letras a menos do que a palavra.
# Colisões: as palavras são tratadas da pontuação mais alta para a
#   mais baixa. Um prefixo só é aceite se:
#   - não for uma palavra do dicionário (ex.: "ma" não pode ser "mais"
#     se "ma" for uma palavra);
#   - não tiver sido dado a uma palavra com pontuação mais alta.
#   Se não for aceite, experimenta-se o prefixo com mais uma letra.
# Entrada: resultados/frequencias_treino.txt (criado no passo 2)
# Saída:   resultados/abreviaturas_metodo3.txt
#   Formato: abreviatura<TAB>palavra
# =====================================================================

FREQ=resultados/frequencias_treino.txt
PALAVRAS=resultados/metodo3_palavras.txt
ESCOLHIDAS=resultados/metodo3_escolhidas.txt
BRUTO=resultados/metodo3_bruto.txt
SAIDA=resultados/abreviaturas_metodo3.txt

if [ -f $FREQ ]
then
    # 1. Trocar as letras acentuadas por maiúsculas (por causa do cut -c,
    #    como no passo 3). Fica "contagem palavra" com as letras trocadas.
    sed 's/á/A/g' $FREQ | sed 's/à/B/g' | sed 's/â/C/g' | sed 's/ã/D/g' |
        sed 's/é/E/g' | sed 's/ê/F/g' | sed 's/í/I/g' | sed 's/ó/O/g' |
        sed 's/ô/P/g' | sed 's/õ/Q/g' | sed 's/ú/U/g' |
        sed 's/ç/Z/g' > $PALAVRAS

    # 2. Escolher as palavras: 4 ou mais letras e pontuação >= 100.
    #    Escreve "pontuação contagem palavra tamanho", da maior para a
    #    menor pontuação.
    gawk '{
        tam=length($2)
        pont=$1*tam
        if(tam>=4){
            if(pont>=100)
                print pont, $1, $2, tam
        }
    }' $PALAVRAS | sort -g -r > $ESCOLHIDAS

    # Só as palavras, uma por linha (para ver se um prefixo é uma palavra)
    gawk '{print $2}' $PALAVRAS > $PALAVRAS.lista

    # 3. Para cada palavra escolhida, procurar o prefixo mais curto aceite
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

    # 4. Voltar a pôr os acentos e escrever no formato pedido
    gawk '{print $1 "\t" $2}' $BRUTO | sed 's/A/á/g' | sed 's/B/à/g' |
        sed 's/C/â/g' | sed 's/D/ã/g' | sed 's/E/é/g' | sed 's/F/ê/g' |
        sed 's/I/í/g' | sed 's/O/ó/g' | sed 's/P/ô/g' | sed 's/Q/õ/g' |
        sed 's/U/ú/g' | sed 's/Z/ç/g' > $SAIDA

    # 5. Resumo
    total=$(gawk '{t=t+$1*length($2)} END{print t}' $PALAVRAS)
    poup=$(gawk '{p=p+$3*(length($2)-length($1))} END{print p}' $BRUTO)
    echo "Palavras diferentes no treino: $(wc -l < $FREQ)"
    echo "Palavras escolhidas (frequentes e compridas): $(wc -l < $ESCOLHIDAS)"
    echo "Abreviaturas geradas: $(wc -l < $SAIDA)"
    echo "Abreviaturas repetidas: $(gawk '{print $1}' $SAIDA | sort | uniq -c | gawk '$1>1' | wc -l)"
    echo "Letras no texto de treino: $total"
    echo "Letras poupadas no texto de treino: $poup ($((poup*100/total))%)"

    rm $PALAVRAS $PALAVRAS.lista $ESCOLHIDAS $BRUTO
else
    echo "O ficheiro $FREQ não existe. Corra primeiro o passo 2."
fi