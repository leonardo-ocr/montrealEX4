# Projeto 4 - COBOL: Processamento de Contas Bancárias

Este repositório contém o código-fonte do programa `PGMCONT`, desenvolvido em COBOL como parte do Projeto 4 da Semana 6 do programa Acelera Maker. O objetivo foi criar um job completo no Mainframe que ordena um arquivo de contas bancárias por agência, processa os dados e gera um relatório com estatísticas.

---

## O que o programa faz

A ideia central do projeto é simples: o banco tem um arquivo com contas de clientes (`CONTAS.TXT`), e o sistema precisa organizar essas contas por agência, exibir os detalhes de cada uma e calcular os totais.

Para isso, o job roda em dois passos:

1. Ordenação: o SORT concatena `CONTAS.TXT` com `CONTAS.NOVAS.TXT` e ordena tudo por agência antes de passar para o programa.
2. Processamento COBOL: o programa `PGMCONT` lê o arquivo já ordenado, grava o detalhe de cada conta no arquivo de saída e, ao detectar a troca de agência, exibe o subtotal daquela agência. No fim, mostra o total geral de contas e o saldo acumulado.

---

## A Copybook — `REGCONTA.CLY`

Criei a copybook `WS-REG-CONTA` conforme especificado no projeto, definindo cada campo do registro:

| Campo          | Tipo            | Descrição                       |
|----------------|-----------------|---------------------------------|
| `NUM-CONTA`    | `PIC 9(08)`     | Número da conta                 |
| `NOME-CLIENTE` | `PIC X(30)`     | Nome do titular                 |
| `AGENCIA`      | `PIC 9(04)`     | Código da agência               |
| `TIPO-CONTA`   | `PIC X(01)`     | `C` = Corrente / `P` = Poupança |
| `SALDO`        | `PIC 9(09)V99`  | Saldo com 2 decimais            |
| `SALDO-SINAL`  | `PIC X(01)`     | `+` = positivo / `-` = negativo |

O registro tem 80 bytes no total, o que reflete no `LRECL=80` definido nos JCLs. O campo `SALDO-SINAL` foi adicionado como solução para representar saldos negativos de forma compatível com o ambiente MVS/38, já que o formato zoned decimal do mainframe não aceita o sinal `-` como caractere literal no campo numérico.

---

## Desafios Extras

Além dos requisitos obrigatórios, implementei todos os desafios extras sugeridos no enunciado:

- Concatenação de arquivos: o `CONTAS.NOVAS.TXT` é concatenado ao arquivo principal antes da ordenação, dentro do próprio STEP01 do JCL.
- Saldo total por agência: o programa controla a quebra de agência e grava o subtotal sempre que a agência muda, antes de iniciar o grupo seguinte.
- Arquivo de saída: em vez de usar apenas `DISPLAY`, o relatório completo é gravado no dataset `HERC01.EXIT.TXT` com `LRECL=132`.
- Validação de saldo inválido: antes de acumular qualquer valor, o programa verifica se o campo `SALDO` é numérico. Se não for, exibe um alerta com o número da conta problemática e segue o processamento normalmente. Ele também diferencia o comportamento entre contas correntes e poupança, saldo negativo em conta corrente é aceito, já que cheque especial existe. Já em conta poupança, o programa emite um alerta e ignora o registro, já que esse tipo de conta não permite saldo abaixo de zero.

---

## Execução no Mainframe (TSO)

O GIF abaixo mostra o job `PRJ4COB` sendo executado via TSO, com os dois steps rodando:

![Execução do job no TSO](assets/gif1.gif)

O SPOOL registrou os dois alertas de poupança com saldo negativo gerados pelo programa:

![Alertas no SPOOL](assets/spool.png)

E aqui o arquivo de saída `EXIT.TXT` gerado pelo programa, com os detalhes de cada conta, subtotais por agência e as estatísticas finais:

![Arquivo de saída EXIT.TXT](assets/exit.png)