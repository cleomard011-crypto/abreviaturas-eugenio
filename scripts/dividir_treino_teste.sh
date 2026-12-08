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

# Variáveis com o caminho de cada ficheiro
CORPUS=dados/corpus.txt
TREINO=dados/treino.txt
TESTE=dados/teste.txt

# if [ -f ficheiro ] verifica se o ficheiro existe antes de continuar
if [ -f $CORPUS ]
then

    # ---------------- Criar o ficheiro de TESTE ----------------
    # tr -d '\r' : apaga o carácter \r (fim de linha do Windows)
    # < $CORPUS  : o tr lê o texto do ficheiro do corpus
    # |          : o pipe envia o resultado do tr para o gawk
    # gawk       : lê o texto linha a linha e decide o que escrever
    # > $TESTE   : guarda no ficheiro de teste o que o gawk escreve
    tr -d '\r' < $CORPUS | gawk '
    BEGIN{
        # BEGIN corre uma só vez, antes de ler a primeira linha
        grupo=1      # posição do parágrafo dentro do grupo (1 a 5)
        vazia=0      # passa a 1 quando aparece uma linha em branco
    }
    {
        # Este bloco corre para cada linha do texto
        # NF é o número de palavras da linha; NF==0 é uma linha vazia
        if(NF==0)
            vazia=1
        if(NF>0){
            # Uma linha com texto depois de uma linha vazia
            # quer dizer que começou um parágrafo novo
            if(vazia==1){
                grupo++            # avança para a posição seguinte
                if(grupo>5)
                    grupo=1        # depois do 5 volta ao 1
                vazia=0
            }
        }
    }
    # Padrão{ação}: só escreve (print) as linhas dos parágrafos na posição 5
    grupo==5{print}
    ' > $TESTE

    # ---------------- Criar o ficheiro de TREINO ----------------
    # É o mesmo programa. Só muda a última linha:
    # agora escreve as linhas dos parágrafos nas posições 1 a 4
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
    # != quer dizer "diferente de"
    grupo!=5{print}
    ' > $TREINO

    # ---------------- Resumo para confirmar a divisão ----------------
    # wc -w conta as palavras de um texto
    # $( ) guarda numa variável o resultado de um comando
    total=$(tr -d '\r' < $CORPUS | wc -w)
    treino=$(wc -w < $TREINO)
    teste=$(wc -w < $TESTE)
    # echo escreve no ecrã; $(( )) faz contas com números inteiros
    echo "Palavras no corpus: $total"
    echo "Palavras no treino: $treino ($((treino*100/total))%)"
    echo "Palavras no teste:  $teste ($((teste*100/total))%)"

else
    # Se o corpus não existir, mostra um aviso e não faz mais nada
    echo "Erro: o ficheiro $CORPUS nao existe"
fi