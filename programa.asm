; ===== DATA =====
a: DW 0
suma_a: DW 0
suma_b: DW 0
main_a: DW 0
main_b: DW 0
main_c: DW 0

; ===== CODE =====

; ---- function suma : int
suma:
LOAD suma_a
LOAD suma_b
ADD
RET
RET

; ---- function main : int
main:
LOAD main_a
LOAD main_b
ADD
STORE main_c
CALL suma
STORE main_c
RET

; ---- entry
CALL main
HALT