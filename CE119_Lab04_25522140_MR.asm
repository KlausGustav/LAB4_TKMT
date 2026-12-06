# CE119 - LAB 04 - Mo rong: chia co dau va doi so co dau
# MSSV: 25522140  (d = 0, N = 25522140)
# Cong cu: MARS 4.5; tat Delayed branching; bat Initialize PC to global 'main'

        .data
sdivs:  .word 7, 2
        .word -7, 2
        .word 7, -2
        .word -7, -2
        .word 0x80000000, -1
svals:  .word -2147483648, -7, 0, 12345
buf:    .space 16
nl:     .asciiz "\n"

        .text
        .globl main
main:
        # Bang 16: moi cap in 2 dong (thuong so du, thap phan): div_sw, div
        la    $s0, sdivs
        li    $s1, 5
mr_a:   lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        move  $a0, $s2
        move  $a1, $s3
        jal   div_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_dec2
        div   $s2, $s3
        mflo  $a0
        mfhi  $a1
        jal   print_dec2
        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, mr_a
        # itoa: -2147483648, -7, 0, 12345
        la    $s0, svals
        li    $s1, 4
mr_b:   lw    $a0, 0($s0)
        la    $a1, buf
        jal   itoa
        la    $a0, buf
        li    $v0, 4
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        bne   $s1, $zero, mr_b
        li    $v0, 10               # thoat
        syscall

# print_dec2: in $a0 va $a1 dang thap phan co dau, cach nhau dau cach, roi xuong dong
print_dec2:
        move  $t8, $a1
        li    $v0, 1
        syscall
        li    $a0, 32
        li    $v0, 11
        syscall
        move  $a0, $t8
        li    $v0, 1
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra

#----------------------------------------------------------------
# div_sw: chia co dau (mo rong) theo quy tac trong slide
#   thuong doi dau khi hai so trai dau; so du = so bi chia - thuong * so chia
#   vao: $a0, $a1 ; ra: $v0 = thuong, $v1 = so du
#   khung 12 byte: $ra, $s0 (so bi chia), $s1 (so chia)
#----------------------------------------------------------------
div_sw:
        addi  $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        bgez  $a0, ds_a
        subu  $a0, $zero, $a0
ds_a:   bgez  $a1, ds_b
        subu  $a1, $zero, $a1
ds_b:   jal   divu_sw
        xor   $t0, $s0, $s1
        bgez  $t0, ds_r
        subu  $v0, $zero, $v0       # doi dau thuong
ds_r:   bgez  $s0, ds_done          # so du cung dau voi so bi chia
        subu  $v1, $zero, $v1
ds_done:
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addi  $sp, $sp, 12
        jr    $ra

#----------------------------------------------------------------
# itoa: doi so co dau sang chuoi thap phan (mo rong)
#   vao: $a0 = gia tri, $a1 = vung dem (>= 12 byte) ; ra: $v0 = do dai chuoi
#   khung 8 byte: $ra, $s0 (1 neu am)
#----------------------------------------------------------------
itoa:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        move  $s0, $zero
        bgez  $a0, it_pos
        li    $t0, 45               # '-'
        sb    $t0, 0($a1)
        addi  $a1, $a1, 1
        subu  $a0, $zero, $a0       # -(-2^31) = 0x80000000, dung khi coi la khong dau
        li    $s0, 1
it_pos: jal   utoa
        addu  $v0, $v0, $s0
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 bit theo giai thuat trong slide (33 buoc)
#   vao: $a0 = so bi chia, $a1 = so chia
#   ra : $v0 = thuong, $v1 = so du ; chia cho 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   so du 64 bit = ($t1:$t0), so chia 64 bit = ($t3:$t2), dem = $t4
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, du_start
        li    $v0, -1
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0              # so du = so bi chia (nua cao = 0)
        move  $t1, $zero
        move  $t2, $zero            # so chia dat o nua cao
        move  $t3, $a1
        move  $v0, $zero            # thuong
        li    $t4, 33
du_loop:
        sll   $v0, $v0, 1           # dich trai thuong
        sltu  $t5, $t1, $t3         # so sanh 64 bit: so du < so chia ?
        bne   $t5, $zero, du_next
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_next
du_sub:
        sltu  $t5, $t0, $t2         # muon tu nua thap
        subu  $t0, $t0, $t2         # so du = so du - so chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1           # bit thuong = 1
du_next:
        sll   $t5, $t3, 31          # dich phai so chia 64 bit
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addi  $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
#   vao: $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra : $v0 = so chu so; chuoi ket thuc bang byte 0
#   khung 16 byte: $ra, $s0 (gia tri con lai), $s1 (vung dem), $s2 (so chu so)
#----------------------------------------------------------------
utoa:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
ut_loop:                            # lay chu so thap nhat truoc (do-while: 0 -> "0")
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0
        addi  $t0, $v1, 48          # '0' + so du
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)         # ket thuc chuoi
        move  $a0, $s1              # dao chuoi chu so
        move  $a1, $zero
        addi  $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# rev_range (LAB 03): dao nguoc cac byte tu chi so l den r trong mang
#   vao: $a0 = dia chi mang, $a1 = l, $a2 = r ; dung: $t0-$t4
#----------------------------------------------------------------
rev_range:
rr_loop:
        slt   $t0, $a1, $a2
        beq   $t0, $zero, rr_end
        addu  $t1, $a0, $a1
        addu  $t2, $a0, $a2
        lb    $t3, 0($t1)
        lb    $t4, 0($t2)
        sb    $t4, 0($t1)
        sb    $t3, 0($t2)
        addi  $a1, $a1, 1
        addi  $a2, $a2, -1
        j     rr_loop
rr_end:
        jr    $ra
