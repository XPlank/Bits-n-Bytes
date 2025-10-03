section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax
    mov r8,99      ; i = 99
    jmp .while_loop
.while_loop:
    cmp rax,0
    je .after_while_loop
    xor rdx,rdx    ; clear rdx before division
    mov rcx,10
    div rcx       ; rax = a / 10, rdx = a % 10
    add rdx,'0'   ; convert to ASCII
    mov byte [buffer + r8], dl ; writes value in DL to buffer[i]
    sub r8,1    ; i--
    jmp .while_loop
.after_while_loop:
    mov rax,1        ; syscall: write
    mov rdi,1        ; file descriptor: stdout
    lea rsi,[buffer+1+r8]   ; buffer to write
    mov r9,99
    sub r9,r8
    mov rdx,r9     ; number of bytes to write
    syscall
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi
    mov r8,rax
    mov r9,rdi
    mov rax,1
    mov rdi,1
    mov rsi,from_str
    mov rdx,from_len
    syscall

    mov rax,1
    mov rdi,1
    mov rsi,r8
    mov rdx,1
    syscall

    mov rax,1
    mov rdi,1
    mov rsi,to_str
    mov rdx,to_len
    syscall

    mov rax,r8
    mov byte [buffer],dl
    mov rax,1
    mov rdi,1
    mov rsi,r9
    mov rdx,1
    syscall

    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }

    push r12
    push r13
    push r14
    push r15

    cmp r12,1
    je .print1

    sub r12,1
    mov r11,r15
    mov r15,r14
    mov r14,r11
    call hanoi

    add r12,1
    mov r11,r15
    mov r15,r14
    mov r14,r11
    jmp .print2

.print1:
    mov rax,1
    mov rdi,1
    mov rsi,shifted_disk
    mov rdx,shifted_len
    syscall

    mov rax,r12
    call printNum

    mov rax,r13
    mov rdi,r14
    call printFromAndTo

    mov rax,1
    mov rdi,1
    mov rsi,newline
    mov rdx,1
    syscall

    jmp .end_hanoi

.print2:
    mov rax,1
    mov rdi,1
    mov rsi,shifted_disk
    mov rdx,shifted_len
    syscall

    mov rax,r12
    call printNum

    mov rax,r13
    mov rdi,r14
    call printFromAndTo

    mov rax,1
    mov rdi,1
    mov rsi,newline
    mov rdx,1
    syscall

    sub r12,1
    mov r11,r15
    mov r15,r13
    mov r13,r11
    call hanoi

    jmp .end_hanoi


.end_hanoi:
    pop r15
    pop r14
    pop r13
    pop r12
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

    xor rax,rax       
    mov rdi, 0         
    mov rsi, input_buf  
    mov rdx, 20
    syscall
    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .run
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1
.run:
    mov r12,rax
    mov r13,a_rod
    mov r14,b_rod
    mov r15,c_rod
    call hanoi
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
