;constants that are kept at end are not working don't know reason


section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.0001

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
six dq 6.0
two dq 2.0
one dq 1.0
temp dq 0.0,0.0
otz dq 120.0
stz dq 720.0
fzfz dq 5040.0
tf dq 24.0
;;;; Fill other constants needed 
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
    sub rsp ,80
    movdqu [rsp],xmm0
    movdqu [rsp+16],xmm1
    movdqu [rsp+32],xmm2
    movdqu [rsp+48],xmm3
    movdqu [rsp+64],xmm4

    movq xmm1,qword[rdi+8] ;magnitude
    movq xmm2,qword[rdi+16] ;angle

    movups xmm0,xmm2
    call cos
    mulsd xmm0,xmm1
    movsd xmm3,xmm0

    movups xmm0,xmm2
    call sin
    mulsd xmm0,xmm1
    movsd xmm4,xmm0

    movq qword[rsi+8],xmm3    
    movq qword[rsi+16],xmm4  

    movdqu xmm0,[rsp]
    movdqu xmm1,[rsp+16]
    movdqu xmm2,[rsp+32]
    movdqu xmm3,[rsp+48]
    movdqu xmm4,[rsp+64]
    add rsp ,80
    
    ret  
;-------------------------------------------------
exp:
    sub rsp,16
    movdqu [rsp],xmm1

    movsd xmm1,[one]
    cmp rdi,0
    je end_exp_loop
exp_loop:
    mulsd xmm1,xmm0
    sub rdi,1
    cmp rdi,0
    jne exp_loop
end_exp_loop:
    movsd xmm0,xmm1

    movdqu xmm1,[rsp]
    add rsp,16    
    ret
;-------------------------------------------------
sin:
    sub rsp ,64
    movdqu [rsp],xmm1
    movdqu [rsp+16],xmm2
    movdqu [rsp+32],xmm3
    movdqu [rsp+48],xmm4

    movsd xmm1,xmm0 ;xmm1=theta
    
    movsd xmm0,xmm1
    mov rdi,0x3
    call exp
    movsd xmm2,xmm0
    divsd xmm2,[six]

    movsd xmm0,xmm1
    mov rdi,0x5
    call exp
    movsd xmm3,xmm0
    divsd xmm3,[otz]

    movsd xmm0,xmm1
    mov rdi,0x7
    call exp
    movsd xmm4,xmm0
    divsd xmm4,[fzfz]

    movsd xmm0,xmm1
    subsd xmm0,xmm2
    addsd xmm0,xmm3
    subsd xmm0,xmm4  

    movdqu xmm1,[rsp]
    movdqu xmm2,[rsp+16]
    movdqu xmm3,[rsp+32]
    movdqu xmm4,[rsp+48]
    add rsp ,64

    ret

cos:
    sub rsp ,64
    movdqu [rsp],xmm1
    movdqu [rsp+16],xmm2
    movdqu [rsp+32],xmm3
    movdqu [rsp+48],xmm4

    movsd xmm1,xmm0 ;xmm1=theta
    
    movsd xmm0,xmm1
    mov rdi,0x2
    call exp
    movsd xmm2,xmm0
    divsd xmm2,[two]

    movsd xmm0,xmm1
    mov rdi,0x4
    call exp
    movsd xmm3,xmm0
    divsd xmm3,[tf]

    movsd xmm0,xmm1
    mov rdi,0x6
    call exp
    movsd xmm4,xmm0
    divsd xmm4,[stz]

    movsd xmm0,[one]
    subsd xmm0,xmm2
    addsd xmm0,xmm3
    subsd xmm0,xmm4  

    movdqu xmm1,[rsp]
    movdqu xmm2,[rsp+16]
    movdqu xmm3,[rsp+32]
    movdqu xmm4,[rsp+48]
    add rsp ,64

    ret
;-------------------------------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
