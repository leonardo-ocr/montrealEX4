       IDENTIFICATION DIVISION.                                                     
       PROGRAM-ID. PGMCONT.                                                         
       ENVIRONMENT DIVISION.                                                        
       INPUT-OUTPUT SECTION.                                                        
       FILE-CONTROL.                                                                
           SELECT ARQ-CONTAS ASSIGN TO UT-S-CONTAS.                                 
           SELECT ARQ-SAIDA  ASSIGN TO UT-S-SAIDA.                                  
       DATA DIVISION.                                                               
       FILE SECTION.                                                                
       FD  ARQ-SAIDA                                                                
           LABEL RECORDS ARE STANDARD                                               
           RECORD CONTAINS 132 CHARACTERS                                           
           BLOCK CONTAINS 0 RECORDS.                                                
       01  REG-SAIDA               PIC X(132).                                      
       FD  ARQ-CONTAS                                                               
           LABEL RECORDS ARE STANDARD                                               
           RECORD CONTAINS 80 CHARACTERS                                            
           BLOCK CONTAINS 0 RECORDS.                                                
       01  REG-CONTA-REC           PIC X(80).                                       
       WORKING-STORAGE SECTION.                                                     
       01  WS-FLAGS.                                                                
           05 WS-EOF-FLAG          PIC X(01) VALUE 'N'.                             
           05 WS-EXIBE-FLAG        PIC X(01) VALUE 'N'.                             
       01  WS-ACUMULADORES.                                                       
           05 WS-TOTAL-CONTAS      PIC 9(05) VALUE ZEROS.                         
           05 WS-SALDO-TOTAL       PIC S9(11)V99   VALUE ZEROS.                   
           05 WS-SALDO-AUX         PIC S9(09)V99 VALUE ZEROS.                     
       01  WS-CONTROLE-AGENCIA.                                                   
           05 WS-AGENCIA-ATUAL     PIC 9(04) VALUE ZEROS.                         
           05 WS-SALDO-AGENCIA     PIC S9(11)V99 VALUE ZEROS.                     
           05 WS-SALDO-AG-ED       PIC -ZZZ,ZZZ,ZZ9.99.                           
       01  WS-REG-CONTA.                                                          
           05 NUM-CONTA            PIC 9(08).                                     
           05 NOME-CLIENTE         PIC X(30).                                     
           05 AGENCIA              PIC 9(04).                                     
           05 TIPO-CONTA           PIC X(01).                                     
           05 SALDO                PIC 9(09)V99.                                  
           05 SALDO-SINAL          PIC X(01).                                     
           05 FILLER               PIC X(26).                                     
       01  WS-LINHA-DET.                                                          
           05 FILLER               PIC X(07) VALUE 'CONTA: '.                     
           05 WS-DET-CONTA         PIC 9(08).                                     
           05 FILLER               PIC X(07) VALUE ' | AG: '.                     
           05 WS-DET-NOME          PIC X(30).                                     
           05 FILLER               PIC X(07) VALUE ' | AG: '.                     
           05 WS-DET-AGENCIA       PIC 9(04).                                     
           05 FILLER               PIC X(09) VALUE ' | TIPO: '.                
           05 WS-DET-TIPO          PIC X(01).                                  
           05 FILLER               PIC X(10) VALUE ' | SALDO: '.               
           05 WS-DET-SALDO         PIC -ZZZ,ZZZ,ZZ9.99.                        
       01  WS-LINHAS-RELATORIO.                                                
           05 WS-LINHA-TRACOS      PIC X(132) VALUE ALL '-'.                   
           05 WS-LINHA-BRANCO      PIC X(132) VALUE SPACES.                    
       01  WS-LINHA-TOT-AG.                                                    
           05 FILLER    PIC X(21) VALUE '*** TOTAL DA AGENCIA '.               
           05 WS-TOT-AG-NUM        PIC 9(04).                                  
           05 FILLER               PIC X(03) VALUE ' = '.                      
           05 WS-TOT-AG-VALOR      PIC -ZZZ,ZZZ,ZZ9.99.                        
       01  WS-LINHA-RESUMO-TIT.                                                
           05 FILLER               PIC X(10) VALUE SPACES.                     
           05 FILLER    PIC X(24) VALUE 'ESTATISTICAS BANCARIAS'.              
       01  WS-LINHA-RESUMO-QTD.                                                
           05 FILLER    PIC X(24) VALUE 'TOTAL DE CONTAS LIDAS : '.            
           05 WS-RES-QTD           PIC 9(05).                                  
       01  WS-LINHA-RESUMO-VAL.                                                
           05 FILLER        PIC X(24) VALUE 'SALDO TOTAL GERAL: '.             
           05 WS-RES-VALOR         PIC -ZZZ,ZZZ,ZZ9.99.                        
       PROCEDURE DIVISION.                                                     
       0000-PRINCIPAL.                                                         
           OPEN INPUT ARQ-CONTAS.                                                    
           OPEN OUTPUT ARQ-SAIDA                                                     
           PERFORM 1000-LER-ARQUIVO.                                                 
           MOVE AGENCIA IN WS-REG-CONTA TO WS-AGENCIA-ATUAL.                         
           PERFORM 2000-PROCESSA-REGISTRO                                            
               UNTIL WS-EOF-FLAG = 'S'.                                              
           PERFORM 3005-EXIBE-TOTAL-AGENCIA.                                         
           PERFORM 3001-EXIBE-RESUMO.                                                
           CLOSE ARQ-CONTAS.                                                         
           CLOSE ARQ-SAIDA                                                           
           STOP RUN.                                                                 
       1000-LER-ARQUIVO.                                                             
           READ ARQ-CONTAS INTO WS-REG-CONTA                                         
               AT END MOVE 'S' TO WS-EOF-FLAG.                                       
       2000-PROCESSA-REGISTRO.                                                       
           IF AGENCIA IN WS-REG-CONTA NOT = WS-AGENCIA-ATUAL                         
              PERFORM 3005-EXIBE-TOTAL-AGENCIA                                       
              MOVE AGENCIA IN WS-REG-CONTA TO WS-AGENCIA-ATUAL                       
              MOVE ZEROS TO WS-SALDO-AGENCIA.                                        
           ADD 1 TO WS-TOTAL-CONTAS.                                                 
           IF SALDO IN WS-REG-CONTA IS NOT NUMERIC                                   
              DISPLAY 'ALERTA: SALDO INVALIDO NA CONTA '                             
                      NUM-CONTA IN WS-REG-CONTA                                      
           ELSE                                                                 
              PERFORM 2100-VALIDA-SINAL.                                        
           PERFORM 1000-LER-ARQUIVO.                                            
       2100-VALIDA-SINAL.                                                       
           MOVE 'S' TO WS-EXIBE-FLAG.                                           
           IF TIPO-CONTA IN WS-REG-CONTA = 'P'                                  
              AND SALDO-SINAL IN WS-REG-CONTA = '-'                             
              DISPLAY 'ALERTA: POUPANCA COM SALDO NEGATIVO NA CONTA '           
                      NUM-CONTA IN WS-REG-CONTA                                 
              MOVE 'N' TO WS-EXIBE-FLAG                                         
           ELSE                                                                 
              IF SALDO-SINAL IN WS-REG-CONTA = '-'                              
                 SUBTRACT SALDO IN WS-REG-CONTA FROM WS-SALDO-TOTAL             
                 SUBTRACT SALDO IN WS-REG-CONTA FROM WS-SALDO-AGENCIA           
              ELSE                                                              
                 ADD SALDO IN WS-REG-CONTA TO WS-SALDO-TOTAL                    
                 ADD SALDO IN WS-REG-CONTA TO WS-SALDO-AGENCIA.                 
           IF WS-EXIBE-FLAG = 'S'                                               
              PERFORM 3000-EXIBE-DETALHE.                                       
       3000-EXIBE-DETALHE.                                                      
           MOVE NUM-CONTA IN WS-REG-CONTA   TO WS-DET-CONTA.                    
           MOVE NOME-CLIENTE IN WS-REG-CONTA TO WS-DET-NOME.                    
           MOVE AGENCIA IN WS-REG-CONTA     TO WS-DET-AGENCIA.                  
           MOVE TIPO-CONTA IN WS-REG-CONTA  TO WS-DET-TIPO.               
           MOVE SALDO IN WS-REG-CONTA       TO WS-SALDO-AUX.              
           IF SALDO-SINAL IN WS-REG-CONTA = '-'                           
              MULTIPLY -1 BY WS-SALDO-AUX.                                
           MOVE WS-SALDO-AUX                TO WS-DET-SALDO.              
           WRITE REG-SAIDA FROM WS-LINHA-DET.                             
       3001-EXIBE-RESUMO.                                                 
           MOVE WS-TOTAL-CONTAS TO WS-RES-QTD.                            
           MOVE WS-SALDO-TOTAL  TO WS-RES-VALOR.                          
           WRITE REG-SAIDA FROM WS-LINHA-BRANCO.                          
           WRITE REG-SAIDA FROM WS-LINHA-TRACOS.                          
           WRITE REG-SAIDA FROM WS-LINHA-RESUMO-TIT.                      
           WRITE REG-SAIDA FROM WS-LINHA-TRACOS.                          
           WRITE REG-SAIDA FROM WS-LINHA-RESUMO-QTD.                      
           WRITE REG-SAIDA FROM WS-LINHA-RESUMO-VAL.                      
           WRITE REG-SAIDA FROM WS-LINHA-TRACOS.                          
       3005-EXIBE-TOTAL-AGENCIA.                                          
           MOVE WS-AGENCIA-ATUAL TO WS-TOT-AG-NUM.                        
           MOVE WS-SALDO-AGENCIA TO WS-TOT-AG-VALOR.                      
           WRITE REG-SAIDA FROM WS-LINHA-BRANCO.                          
           WRITE REG-SAIDA FROM WS-LINHA-TOT-AG.                          