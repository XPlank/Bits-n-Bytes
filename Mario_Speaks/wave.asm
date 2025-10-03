;rdi rsi rdx rcx
section.data:
    sample dw 30000
    zero dw 0
    sam_rate dd 44100
    two dq 2.0
section.text:
    global generate_wave

generate_wave:
    mov r8,rdi ; buffer
    mov r9,rsi ; frames
    mov r10,rdx ; frequency

    cmp r10,0 
    je .initilalize
initilalize:
    mov rdi,r8
    mov r11,0
in_loop:
    cmp r11,r9
    jge .end
    movw [rdi],[zero]
    add rdi,2
    add r11,1
    jmp .in_loop
end:
    jmp .next
next:
    mov r11,[sam_rate]
    mov r12,r10
    mul r12,2
    mov rdx,0
    mov rax,r11
    div r12
    mov r12,rax ;halfperiod
    mov r13,r12 ;counter

    mov r11,0
    mov rdi,r8
    jmp .loop
loop:
    cmp r11,r9
    jge .end2
    movw [rdi],[sample]
    sub r13,1
    add rdi,2
    add r11,1
    cmp r13,0
    jle .flip
flip:
    mov r13,r12
    jmp .loop
end2:
    ret
    
