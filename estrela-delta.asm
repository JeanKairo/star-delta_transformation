ORG 0000H  

MOV TMOD, #01H         ; Configura o Timer 0 no Modo 1 (16-bit Timer)
MOV R7, #00H           ; Define o sentido inicial do motor como horário

AGUARDAR_INICIO:
    JNB P2.7, CONFIGURAR   ; Fica esperando o botão de inicialização ser pressionado
    SJMP AGUARDAR_INICIO

CONFIGURAR:
    MOV A, #00H        ; Zera o acumulador
    MOV B, #014H       ; Define B para 20d, que será usado para cálculo do tempo
    
    JB P2.2, TEMPO_4S
RETORNO_TEMPO_4S:
    JB P2.1, TEMPO_2S
RETORNO_TEMPO_2S:
    JB P2.0, TEMPO_1S
RETORNO_TEMPO_1S:
    ADD A, #01H
    MUL AB             ; Multiplica o tempo
    MOV R0, A          ; Armazena o tempo de comutação em R0

    JB P2.7, DESLIGAR  ; Se o botão de desligar for pressionado, para o motor
    JB P2.6, INICIAR_SENTIDO_HORARIO  ; Se pressionado, inicia no sentido horário
    JNB P2.6, INICIAR_SENTIDO_ANTI_HORARIO ; Se não pressionado, inicia no sentido anti-horário

TEMPO_4S:
    ADD A, #04H
    SJMP RETORNO_TEMPO_4S

TEMPO_2S:
    ADD A, #02H
    SJMP RETORNO_TEMPO_2S

TEMPO_1S:
    ADD A, #01H
    SJMP RETORNO_TEMPO_1S

INICIAR_SENTIDO_HORARIO:
    MOV R7, #00H      ; Define o sentido como horário
    CLR P1.0          ; Liga o relé para configuração estrela
    SJMP CONTADOR_TEMPO

PARAR_ESTRELA_HORARIO:
    SETB P1.0         ; Desliga o relé estrela
    MOV R0, #02H      ; Tempo de 100ms antes da troca para triângulo
    SJMP CONTADOR_TEMPO

LIGAR_TRIANGULO_HORARIO:
    CLR P1.1          ; Liga o relé da configuração triângulo
    SJMP PRONTO_HORARIO

INICIAR_SENTIDO_ANTI_HORARIO:
    MOV R7, #01H      ; Define o sentido como anti-horário
    CLR P1.2          ; Liga o relé da configuração estrela reversa
    SJMP CONTADOR_TEMPO

PARAR_ESTRELA_ANTI_HORARIO:
    SETB P1.2         ; Desliga o relé estrela reversa
    MOV R0, #02H      ; Tempo de 100ms antes da troca para triângulo
    SJMP CONTADOR_TEMPO

LIGAR_TRIANGULO_ANTI_HORARIO:
    CLR P1.3          ; Liga o relé da configuração triângulo reverso
    SJMP PRONTO_ANTI_HORARIO

TEMPORIZADOR_100MS:
    MOV TL0, #0B0H
    MOV TH0, #03CH
    MOV TCON, #010H   ; Ativa o timer
    JNB TCON.5, $     ; Espera o tempo do timer acabar
    DEC R0            ; Decrementa o tempo restante
    SJMP CONTADOR_TEMPO

CONTADOR_TEMPO:
    JNB P1.0, IGNORAR_DESLIGAMENTO
    JB P2.7, DESLIGAR

IGNORAR_DESLIGAMENTO:
    CJNE R0, #00H, TEMPORIZADOR_100MS  
    MOV TCON, #00H    ; Para o Timer

FIM_TEMPORIZADOR:
    MOV A, R7         ; Copia o estado do motor para o acumulador
    JNB P1.0, PARAR_ESTRELA_HORARIO
    JNB P1.2, PARAR_ESTRELA_ANTI_HORARIO
    JB ACC.1, ESPERAR_3S_PARADA
    JNB ACC.0, LIGAR_TRIANGULO_HORARIO
    JB ACC.0, LIGAR_TRIANGULO_ANTI_HORARIO

PRONTO_HORARIO:
    JB P2.7, DESLIGAR
    JNB P2.6, INVERTER_SENTIDO
    SJMP PRONTO_HORARIO

PRONTO_ANTI_HORARIO:
    JB P2.7, DESLIGAR
    JB P2.6, INVERTER_SENTIDO
    SJMP PRONTO_ANTI_HORARIO

DESLIGAR:
    SETB P1.0
    SETB P1.1
    SETB P1.2
    SETB P1.3
    MOV A, R7         ; Armazena o estado atual
    SETB ACC.1
    MOV R7, A
    SJMP ESPERAR_3S

INVERTER_SENTIDO:
    SJMP DESLIGAR

ESPERAR_3S:
    MOV R0, #03CH     ; Define 3 segundos de espera
    CLR P1.7          ; Indica que está aguardando
    SJMP CONTADOR_TEMPO

ESPERAR_3S_PARADA:
    MOV A, R7
    CLR ACC.1
    MOV R7, A
    SETB P1.7         ; Indica que a espera de 3 segundos terminou
    LJMP AGUARDAR_INICIO