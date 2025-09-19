# Funcionamento do Sistema de Partida Estrela-Triângulo

Assembly do microcontrolador 8051 no simulador EdSim51

##  Passo a Passo do Funcionamento 

**1. O operador inicia o motor pressionando o botão de partida (`P2.7`).**  

**2. O tempo de comutação é selecionado usando os botões (`P2.0`, `P2.1`, `P2.2`):**  

   - 🔹 `P2.0 pressionado` → 1 segundo antes da troca para triângulo.  
   - 🔹 `P2.1 pressionado` → 2 segundos.  
   - 🔹 `P2.2 pressionado` → 4 segundos.  

**3. O motor liga na configuração estrela (`P1.0` ou `P1.2`) para reduzir a corrente de partida.**  

**4. Após o tempo selecionado, a configuração estrela desliga e o motor muda para triângulo (`P1.1` ou `P1.3`).**  

**5. Se o operador quiser inverter o sentido de rotação (`P2.6`), o motor desliga e aguarda 3 segundos antes de reiniciar no sentido oposto.**  

**6. Se o operador pressionar `P2.7` novamente, o motor desliga completamente.**  
