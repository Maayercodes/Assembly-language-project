org 100h

    jmp main

menu_str  db 13,10,'=================================',13,10
          db '     NUMBER BASE CONVERTER',13,10
          db '=================================',13,10
          db ' 1. Decimal  --> Binary',13,10
          db ' 2. Decimal  --> Hexadecimal',13,10
          db ' 3. Binary   --> Decimal',13,10
          db ' 4. Hex      --> Decimal',13,10
          db ' 5. Exit',13,10
          db '=================================',13,10
          db ' Choice (1-5): $'
dec_msg   db 13,10,'Enter Decimal (0-65535): $'
bin_msg   db 13,10,'Enter Binary (0s and 1s): $'
hex_msg   db 13,10,'Enter Hex (0-9, A-F): $'
res_msg   db 13,10,'Result: $'
cont_msg  db 13,10,'Press any key...$'
bye_msg   db 13,10,'Allah Hafiz!',13,10,'$'

main:
    mov ax, 0003h
    int 10h

menu_loop:
    mov dx, menu_str
    mov ah, 09h
    int 21h

    mov ah, 01h
    int 21h

    cmp al, '1'
    je  opt1
    cmp al, '2'
    je  opt2
    cmp al, '3'
    je  opt3
    cmp al, '4'
    je  opt4
    cmp al, '5'
    je  opt5
    jmp menu_loop

opt1:
    mov dx, dec_msg
    mov ah, 09h
    int 21h
    call read_dec
    mov dx, res_msg
    mov ah, 09h
    int 21h
    mov ax, bx
    call print_bin
    call any_key
    jmp menu_loop

opt2:
    mov dx, dec_msg
    mov ah, 09h
    int 21h
    call read_dec
    mov dx, res_msg
    mov ah, 09h
    int 21h
    mov ax, bx
    call print_hex
    call any_key
    jmp menu_loop

opt3:
    mov dx, bin_msg
    mov ah, 09h
    int 21h
    call read_bin
    mov dx, res_msg
    mov ah, 09h
    int 21h
    mov ax, bx
    call print_dec
    call any_key
    jmp menu_loop

opt4:
    mov dx, hex_msg
    mov ah, 09h
    int 21h
    call read_hex
    mov dx, res_msg
    mov ah, 09h
    int 21h
    mov ax, bx
    call print_dec
    call any_key
    jmp menu_loop

opt5:
    mov dx, bye_msg
    mov ah, 09h
    int 21h
    mov ax, 4C00h
    int 21h

read_dec:
    xor bx, bx
rd_loop:
    mov ah, 01h
    int 21h
    cmp al, 13
    je  rd_done
    cmp al, '0'
    jb  rd_loop
    cmp al, '9'
    ja  rd_loop
    sub al, '0'
    xor ah, ah
    push ax
    mov ax, bx
    mov cx, 10
    mul cx
    pop cx
    add ax, cx
    mov bx, ax
    jmp rd_loop
rd_done:
    ret

read_bin:
    xor bx, bx
rb_loop:
    mov ah, 01h
    int 21h
    cmp al, 13
    je  rb_done
    cmp al, '0'
    je  rb_zero
    cmp al, '1'
    jne rb_loop
    shl bx, 1
    or  bx, 1
    jmp rb_loop
rb_zero:
    shl bx, 1
    jmp rb_loop
rb_done:
    ret

read_hex:
    xor bx, bx
rh_loop:
    mov ah, 01h
    int 21h
    cmp al, 13
    je  rh_done
    cmp al, 'a'
    jb  rh_check
    cmp al, 'f'
    ja  rh_check
    sub al, 32
rh_check:
    cmp al, '0'
    jb  rh_loop
    cmp al, '9'
    jbe rh_digit
    cmp al, 'A'
    jb  rh_loop
    cmp al, 'F'
    ja  rh_loop
    sub al, 'A'
    add al, 10
    jmp rh_add
rh_digit:
    sub al, '0'
rh_add:
    xor ah, ah
    push ax
    mov ax, bx
    mov cx, 16
    mul cx
    pop cx
    add ax, cx
    mov bx, ax
    jmp rh_loop
rh_done:
    ret

print_bin:
    xor cx, cx
    mov si, 2
pb_divide:
    xor dx, dx
    div si
    push dx
    inc cx
    cmp ax, 0
    jne pb_divide
pb_print:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop pb_print
    ret

print_hex:
    mov bx, ax

    mov ah, 02h
    mov dl, '0'
    int 21h
    mov dl, 'x'
    int 21h

    xor si, si

    mov ax, bx
    mov cl, 12
    shr ax, cl
    and ax, 0Fh
    call ph_nibble

    mov ax, bx
    mov cl, 8
    shr ax, cl
    and ax, 0Fh
    call ph_nibble

    mov ax, bx
    mov cl, 4
    shr ax, cl
    and ax, 0Fh
    call ph_nibble

    mov ax, bx
    and ax, 0Fh
    call ph_char
    ret

ph_nibble:
    cmp al, 0
    jne ph_nz
    cmp si, 1
    jne ph_skip
ph_nz:
    mov si, 1
    call ph_char
ph_skip:
    ret

ph_char:
    cmp al, 9
    jbe ph_digit
    add al, 'A' - 10
    jmp ph_show
ph_digit:
    add al, '0'
ph_show:
    mov ah, 02h
    mov dl, al
    int 21h
    ret

print_dec:
    xor cx, cx
    mov si, 10
pd_divide:
    xor dx, dx
    div si
    push dx
    inc cx
    cmp ax, 0
    jne pd_divide
pd_print:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop pd_print
    ret

any_key:
    mov dx, cont_msg
    mov ah, 09h
    int 21h
    mov ah, 00h
    int 16h
    ret