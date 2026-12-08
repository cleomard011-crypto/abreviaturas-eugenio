#!/bin/bash
# =====================================================================
# Script: dividir_treino_teste.sh
# Objetivo: dividir o corpus em duas partes:
#   - treino (80%): texto usado para criar os dicionários de abreviaturas
#   - teste  (20%): texto que os dicionários nunca viram, usado para
#                   medir a poupança de teclas de forma justa
# Método: os parágrafos são contados em grupos de 5 (1,2,3,4,5,1,2,...).
#   O 5.º parágrafo de cada grupo vai para o teste (1 em 5 = 20%).
#   Os parágrafos 1 a 4 vão para o treino (4 em 5 = 80%).
#   Assim o teste fica espalhado por todo o corpus e, como não há nada
#   ao acaso, o resultado é sempre o mesmo (divisão reproduzível).
# =====================================================================

CORPUS=dados/corpus.txt
TREINO=dados/treino.txt
TESTE=dados/teste.txt

if [ -f $CORPUS ]
then

    # Teste: parágrafos na posição 5
    tr -d '\r' < $CORPUS | gawk '
    BEGIN{
        grupo=1
        vazia=0
    }
    {
        if(NF==0)
            vazia=1
        if(NF>0){
            # texto depois de linha vazia = parágrafo novo
            if(vazia==1){
                grupo++
                if(grupo>5)
                    grupo=1
                vazia=0
            }
        }
    }
    grupo==5{print}
    ' > $TESTE

    # Treino: o mesmo programa, parágrafos nas posições 1 a 4
    tr -d '\r' < $CORPUS | gawk '
    BEGIN{
        grupo=1
        vazia=0
    }
    {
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
    }
    grupo!=5{print}
    ' > $TREINO

    # Resumo
    total=$(tr -d '\r' < $CORPUS | wc -w)
    treino=$(wc -w < $TREINO)
    teste=$(wc -w < $TESTE)
    echo "Palavras no corpus: $total"
    echo "Palavras no treino: $treino ($((treino*100/total))%)"
    echo "Palavras no teste:  $teste ($((teste*100/total))%)"

else
    echo "Erro: o ficheiro $CORPUS nao existe"
fi