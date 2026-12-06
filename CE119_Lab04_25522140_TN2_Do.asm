# CE119 - LAB 04 - TN2 Buoc 2.4: do so lenh cua multu_sw
# MSSV: 25522140  (d = 0, N = 25522140)
# Cong cu: MARS 4.5; tat Delayed branching; bat Initialize PC to global 'main'
        .text
        .globl main
main:
        li    $a0, 25522140
        li    $a1, 25522140
        jal   multu_sw
        li    $v0, 10               # thoat
        syscall

# Phep do doi chung (phan cung): thay ba dong jal/main bang
#   multu $a0, $a1 ; mfhi $t0 ; mflo $t1

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit theo giai thuat dich-cong
#   vao: $a0 = so bi nhan, $a1 = so nhan
#   ra : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
#   thanh ghi so bi nhan 64 bit = ($t1:$t0); dem vong = $t2
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0              # so bi nhan, nua thap
        move  $t1, $zero            # so bi nhan, nua cao
        move  $v0, $zero            # tich, nua thap
        move  $v1, $zero            # tich, nua cao
        li    $t2, 32
mu_loop:
        andi  $t3, $a1, 1           # buoc 1: bit 0 cua so nhan
        beq   $t3, $zero, mu_shift
        addu  $v0, $v0, $t0         # tich = tich + so bi nhan (64 bit)
        sltu  $t3, $v0, $t0         # nho tu nua thap
        addu  $v1, $v1, $t1
        addu  $v1, $v1, $t3
mu_shift:
        srl   $t3, $t0, 31          # buoc 2: dich trai so bi nhan 64 bit
        sll   $t1, $t1, 1
        or    $t1, $t1, $t3
        sll   $t0, $t0, 1
        srl   $a1, $a1, 1           # buoc 3: dich phai so nhan
        addi  $t2, $t2, -1
        bne   $t2, $zero, mu_loop
        jr    $ra
