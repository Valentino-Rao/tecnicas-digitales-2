       ;       ------------------------- Caso 1 (a): solo saltos condicionales
       mov     R0,#4 ; g = 4
       mov     R1,#5 ; h = 5
       cmp     R0,R1 ; g >= h ?
       blt     else1a ; si g < h salta al else
       add     R0,R0,R1 ; g = g + h
       b       fin1a
else1a sub     R0,R0,R1 ; g = g - h
       ;       ------------------------- Caso 1 (b): instrucciones condicionales
fin1a  mov     R0,#4 ; g = 4
       mov     R1,#5 ; h = 5
       cmp     R0,R1 ; g >= h ?
       addge   R0,R0,R1 ; g = g + h (si g >= h)
       sublt   R0,R0,R1 ; g = g - h (si g < h)

       ;       ------------------------- Caso 2 (a): solo saltos condicionales
       mov     R0,#4 ; g = 4
       mov     R1,#5 ; h = 5
       cmp     R0,R1 ; g < h ?
       bge     else2a ; si g >= h salta al else
       add     R1,R1,#1 ; h = h + 1
       b       fin2a
else2a lsl     R1,R1,#1 ; h = h * 2 (corrimiento de 1 bit)
       ;       ------------------------- Caso 2 (b): instrucciones condicionales
fin2a  mov     R0,#4 ; g = 4
       mov     R1,#5 ; h = 5
       cmp     R0,R1 ; g < h ?
       addlt   R1,R1,#1 ; h = h + 1 (si g < h)
       lslge   R1,R1,#1 ; h = h * 2 (si g >= h)

       ;       Resultado con g=4, h=5: caso 1 -> R0 = -1 ; caso 2 -> R1 = 6
       end
       ;       ==============================================================
