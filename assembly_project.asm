org 100h

section .data
filename db 'bank.txt',0

menu db 13,10,'===== MINI BANK SYSTEM =====',13,10
     db '1. View Balance',13,10
     db '2. Deposit',13,10
     db '3. Withdraw',13,10
     db '4. Exit',13,10
     db 'Choose option: $'

msg_bal db 13,10,'Current Balance: $'
msg_dep db 13,10,'Enter deposit (1-9): $'
msg_wit db 13,10,'Enter withdraw (1-9): $'
msg_err db 13,10,'File error!$'
newline db 13,10,'$'

section .bss
handle resw 1
balance resw 1
buffer resb 5

section .text
start:

call load_balance

main_menu:
mov ah,09h
mov dx,menu
int 21h

mov ah,01h
int 21h

cmp al,'1'
je view_balance
cmp al,'2'
je deposit
cmp al,'3'
je withdraw
cmp al,'4'
je exit

jmp main_menu

; ---------------- VIEW BALANCE ----------------
view_balance:
mov ah,09h
mov dx,msg_bal
int 21h

call print_balance
jmp main_menu

; ---------------- DEPOSIT ----------------
deposit:
mov ah,09h
mov dx,msg_dep
int 21h

mov ah,01h
int 21h
sub al,30h
add [balance],al

call save_balance
jmp main_menu

; ---------------- WITHDRAW ----------------
withdraw:
mov ah,09h
mov dx,msg_wit
int 21h

mov ah,01h
int 21h
sub al,30h

cmp [balance],al
jb main_menu

sub [balance],al

call save_balance
jmp main_menu

; ---------------- EXIT ----------------
exit:
mov ah,4Ch
int 21h

; =================================================
; LOAD BALANCE FROM FILE
; =================================================
load_balance:
mov ah,3Dh
mov al,0
mov dx,filename
int 21h
jc create_file

mov [handle],ax

mov bx,ax
mov ah,3Fh
mov cx,4
mov dx,buffer
int 21h

mov si,buffer
call ascii_to_num
mov [balance],ax

mov bx,[handle]
mov ah,3Eh
int 21h
ret

create_file:
mov ah,3Ch
mov cx,0
mov dx,filename
int 21h

mov [handle],ax
mov word [balance],1000

call save_balance
ret

; =================================================
; SAVE BALANCE TO FILE
; =================================================
save_balance:
mov ax,[balance]
mov di,buffer
call num_to_ascii

mov ah,3Ch
mov cx,0
mov dx,filename
int 21h
mov [handle],ax

mov bx,ax
mov ah,40h
mov cx,4
mov dx,buffer
int 21h

mov bx,[handle]
mov ah,3Eh
int 21h
ret

; =================================================
; PRINT BALANCE
; =================================================
print_balance:
mov ax,[balance]
mov di,buffer
call num_to_ascii

mov ah,09h
mov dx,buffer
int 21h
ret

; =================================================
; ASCII -> NUMBER
; =================================================
ascii_to_num:
xor ax,ax
mov cx,4

next1:
mov bl,[si]
sub bl,30h
imul ax,10
add ax,bx
inc si
loop next1
ret

; =================================================
; NUMBER -> ASCII
; =================================================
num_to_ascii:
add di,3
mov cx,4

next2:
xor dx,dx
mov bx,10
div bx
add dl,30h
mov [di],dl
dec di
loop next2

mov byte [buffer+4],'$'
ret