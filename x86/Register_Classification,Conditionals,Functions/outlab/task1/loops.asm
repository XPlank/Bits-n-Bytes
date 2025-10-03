section .data
    buffer  db 20 dup(0)     ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num     resq 1     ; 64-bit integer

section .text
    global _start ; essentially just means start here


_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Take in number as input from user
    ; You can do this using read(0, input_buffer, size) syscall, syscall number for read is 0
    ; Make sure your input buffer is stored in rsi :)
    xor rax,rax       
    mov rdi, 0         
    mov rsi, input_buf  
    mov rdx, 20         
    syscall
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; The below code simply converts input string to a number, don't worry about it
    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
    ; Now RAX contains the number entered

    ; Implement following C code:
    ; int a = 0;
    ; int b = 1;
    ; for (int i=0; i < n; i++) {
    ;     int c = a + b;
    ;     a = b;
    ;     b = c;
    ; }
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    xor r8,r8        ; a = 0
    mov r9,1         ; b = 1
    xor r10,r10      ; c = 0
    mov r11,0      ; i = 0
    mov r12,rax      ; n = input number
    jmp .loop
.loop:
    cmp r12,r11       ; if n == 0, skip loop
    je .after_loop
    mov r10,r8       ; c = a
    add r10,r9       ; c = a + b
    mov r8,r9        ; a = b
    mov r9,r10       ; b = c
    add r11,1       ; i++
    jmp .loop
.after_loop:
    mov rax,r8       ; move result (a) to rax for printing
    jmp .find_buffer
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Print the result
    ; C code is:
    ; i = 19
    ; while (a > 0) {
    ;   buff[i] = a % 10 + '0'; Note you must access only the lower 8 bits of your register storing a here :) for example, for rdx, lower 8 bits are stored in dl
    ;   a /= 10;
    ;   i--;
    ; }
    ; write(1, buff + i + 1, 19 - i); 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.find_buffer:  
    mov r11,19      ; i = 19
    cmp rax,0
    je .handle_zero
    jmp .while_loop
.while_loop:
    cmp rax,0
    je .after_while_loop
    xor rdx,rdx    ; clear rdx before division
    mov rcx,10
    div rcx       ; rax = a / 10, rdx = a % 10
    add rdx,'0'   ; convert to ASCII
    mov byte [buffer + r11], dl ; writes value in DL to buffer[i]
    sub r11,1    ; i--
    jmp .while_loop
.after_while_loop:
    mov rax,1        ; syscall: write
    mov rdi,1        ; file descriptor: stdout
    lea rsi,[buffer+1+r11]   ; buffer to write
    mov r13,19
    sub r13,r11
    mov rdx,r13     ; number of bytes to write
    syscall
    jmp .end_program
.handle_zero:
    xor rdx,rdx
    add rdx,'0'
    mov byte [buffer + r11], dl
    sub r11,1
    jmp .after_while_loop
.end_program:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov rax, 60              ; syscall: exit
    xor rdi, rdi             ; exit code 0
    syscall
