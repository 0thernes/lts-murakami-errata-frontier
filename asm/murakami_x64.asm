; SPDX-License-Identifier: Apache-2.0
; Copyright (c) 2026 Alexander Stephen Donahue
;
; Hand-written x86-64 NASM Assembly (Microsoft x64 ABI: win64)
; Implements exact 64-bit integer Murakami-Ushijima reduced discriminant `mu_disc_x64(const int64_t v[6])`
; and exact `GL_2(F_p)` trace-fiber counter `gl2_trace_x64(uint64_t p, uint64_t t)`.

default rel
section .text

global mu_disc_x64
global gl2_trace_x64

; ---------------------------------------------------------------------------
; int64_t mu_disc_x64(const int64_t v[6])
;   rcx -> pointer to [a, b, c, d, e, f]
;   Returns c2^2 - 4*c3*c1 in rax (exact int64_t).
;   Preserves non-volatile rbx, rbp, rsi, rdi, r12-r15.
; ---------------------------------------------------------------------------
mu_disc_x64:
    push rbx
    push rbp
    push rsi
    push rdi
    push r12
    push r13
    push r14
    push r15
    sub rsp, 64             ; local stack slots for r1..r4, s1..s3, c3

    mov r8,  [rcx + 0]      ; a
    mov r9,  [rcx + 8]      ; b
    mov r10, [rcx + 16]     ; c
    mov r11, [rcx + 24]     ; d
    mov r12, [rcx + 32]     ; e
    mov r13, [rcx + 40]     ; f

    ; r1 = a*b*c
    mov rax, r8
    imul rax, r9
    imul rax, r10
    mov [rsp + 0], rax      ; r1

    ; r2 = b*d*f
    mov rax, r9
    imul rax, r11
    imul rax, r13
    mov [rsp + 8], rax      ; r2

    ; r3 = a*e*f
    mov rax, r8
    imul rax, r12
    imul rax, r13
    mov [rsp + 16], rax     ; r3

    ; r4 = c*d*e
    mov rax, r10
    imul rax, r11
    imul rax, r12
    mov [rsp + 24], rax     ; r4

    ; s1 = a*b*d*e
    mov rax, r8
    imul rax, r9
    imul rax, r11
    imul rax, r12
    mov [rsp + 32], rax     ; s1

    ; s2 = a*c*d*f
    mov rax, r8
    imul rax, r10
    imul rax, r11
    imul rax, r13
    mov [rsp + 40], rax     ; s2

    ; s3 = b*c*e*f
    mov rax, r9
    imul rax, r10
    imul rax, r12
    imul rax, r13
    mov [rsp + 48], rax     ; s3

    ; Load r1..r4 into r8..r11, s1..s3 into r12..r14 (s4 = 1)
    mov r8,  [rsp + 0]      ; r1
    mov r9,  [rsp + 8]      ; r2
    mov r10, [rsp + 16]     ; r3
    mov r11, [rsp + 24]     ; r4
    mov r12, [rsp + 32]     ; s1
    mov r13, [rsp + 40]     ; s2
    mov r14, [rsp + 48]     ; s3

    ; c3 = (r1 + r2 + r3 + r4) + (s1 + s2 + s3 + 1)
    mov rax, r8
    add rax, r9
    add rax, r10
    add rax, r11
    add rax, r12
    add rax, r13
    add rax, r14
    add rax, 1
    mov [rsp + 56], rax     ; save c3

    ; e2r = r1*(r2+r3+r4) + r2*(r3+r4) + r3*r4
    mov rbx, r10
    add rbx, r11            ; r3+r4
    mov rdx, rbx
    imul rdx, r9            ; r2*(r3+r4)
    add rbx, r9             ; r2+r3+r4
    imul rbx, r8            ; r1*(r2+r3+r4)
    add rbx, rdx
    mov rdx, r10
    imul rdx, r11           ; r3*r4
    add rbx, rdx            ; rbx = e2r

    ; e2s = s1*(s2+s3+1) + s2*(s3+1) + s3*1
    mov rbp, r14
    add rbp, 1              ; s3+1
    mov rdx, rbp
    imul rdx, r13           ; s2*(s3+1)
    add rbp, r13            ; s2+s3+1
    imul rbp, r12           ; s1*(s2+s3+1)
    add rbp, rdx
    add rbp, r14            ; rbp = e2s

    ; c2 = e2r - e2s -> rsi
    mov rsi, rbx
    sub rsi, rbp

    ; e3r = r1*r2*(r3+r4) + r3*r4*(r1+r2)
    mov rax, r8
    imul rax, r9            ; r1*r2
    mov rdx, r10
    add rdx, r11            ; r3+r4
    imul rax, rdx
    mov rdi, rax            ; rdi = r1*r2*(r3+r4)

    mov rax, r10
    imul rax, r11           ; r3*r4
    mov rdx, r8
    add rdx, r9             ; r1+r2
    imul rax, rdx
    add rdi, rax            ; rdi = e3r

    ; e3s = s1*s2*(s3+1) + s3*(s1+s2)
    mov rax, r12
    imul rax, r13           ; s1*s2
    mov rdx, r14
    add rdx, 1              ; s3+1
    imul rax, rdx
    add rdi, rax

    mov rax, r12
    add rax, r13            ; s1+s2
    imul rax, r14           ; s3*(s1+s2)
    add rdi, rax            ; rdi = c1 = e3r + e3s

    ; disc = c2*c2 - 4*c3*c1
    mov rax, rsi
    imul rax, rsi           ; c2^2
    mov rdx, [rsp + 56]     ; c3
    imul rdx, rdi           ; c3*c1
    shl rdx, 2              ; 4*c3*c1
    sub rax, rdx            ; disc = c2^2 - 4*c3*c1

    add rsp, 64
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbp
    pop rbx
    ret

; ---------------------------------------------------------------------------
; uint64_t gl2_trace_x64(uint64_t p, uint64_t t)
;   rcx = p (>= 2), rdx = t (0 <= t < p)
;   Counts invertible 2x2 matrices over Z/pZ with trace t.
;   Returns exact count in rax.
; ---------------------------------------------------------------------------
gl2_trace_x64:
    push rbx
    push rbp
    push rsi
    push rdi
    push r12
    push r13
    push r14
    push r15

    mov r8, rcx             ; p
    mov r9, rdx             ; t
    xor r15, r15            ; count = 0
    xor r10, r10            ; a = 0
.loop_a:
    cmp r10, r8
    jae .done_a
    ; d = (t + p - a) % p
    mov rax, r9
    add rax, r8
    sub rax, r10
    xor rdx, rdx
    div r8                  ; rdx = d
    mov rax, r10
    imul rax, rdx
    xor rdx, rdx
    div r8
    mov r11, rdx            ; r11 = (a*d) % p

    xor r12, r12            ; b = 0
.loop_b:
    cmp r12, r8
    jae .next_a
    xor r13, r13            ; c = 0
.loop_c:
    cmp r13, r8
    jae .next_b
    mov rax, r12
    imul rax, r13
    xor rdx, rdx
    div r8                  ; rdx = (b*c) % p
    cmp r11, rdx
    je .skip_inc
    inc r15
.skip_inc:
    inc r13
    jmp .loop_c
.next_b:
    inc r12
    jmp .loop_b
.next_a:
    inc r10
    jmp .loop_a
.done_a:
    mov rax, r15
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbp
    pop rbx
    ret
