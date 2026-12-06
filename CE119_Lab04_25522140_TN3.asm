# CE119 - LAB 04 - TN3: phep chia va doi so sang chuoi
# MSSV: 25522140  (d = 0, N = 25522140)
# Cong cu: MARS 4.5; tat Delayed branching; bat Initialize PC to global 'main'

        .data
divs:   .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25522140, 10                # N : 10
        .word 12345, 0
vals:   .word 0, 7, 10, 0xFFFFFFFF, 25522140, 1000000000   # 1000000000 + d, d = 0
vals3:  .word 0xFFFFFFFF, 25522140, 9
buf:    .space 16
slash:  .asciiz " / "
nl:     .asciiz "\n"

        .text
        .globl main
main:
        # Buoc 3.2: moi cap in 2 dong (thuong so du): divu_sw, divu
        la    $s0, divs
        li    $s1, 5
t3_a:   lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        divu  $s2, $s3
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, t3_a
        # Buoc 3.3: chuoi do utoa tao ra, dau /, roi gia tri in bang syscall 36
        la    $s0, vals
        li    $s1, 6
t3_b:   lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa
        la    $a0, buf
        li    $v0, 4
        syscall
        la    $a0, slash
        li    $v0, 4
        syscall
        move  $a0, $s2
        li    $v0, 36
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        bne   $s1, $zero, t3_b
        # Cau 3.3: x / 10 bang nhan voi 0xCCCCCCCD (multu, mfhi, srl 3); cot 2 la divu
        la    $s0, vals3
        li    $s1, 3
        li    $s3, 0xCCCCCCCD
t3_c:   lw    $s2, 0($s0)
        multu $s2, $s3
        mfhi  $a0
        srl   $a0, $a0, 3
        li    $v0, 36
        syscall
        la    $a0, slash
        li    $v0, 4
        syscall
        li    $t0, 10
        divu  $s2, $t0
        mflo  $a0
        li    $v0, 36
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        bne   $s1, $zero, t3_c
        li    $v0, 10               # thoat
        syscall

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

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
