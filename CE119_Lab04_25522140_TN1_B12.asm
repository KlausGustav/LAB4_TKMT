# CE119 - LAB 04 - TN1 Buoc 1.2: add va addu
# MSSV: 25522140  (d = 0, N = 25522140)
# Cong cu: MARS 4.5; tat Delayed branching; bat Initialize PC to global 'main'

# Chay tung buoc (Step). Dong cuoi (add, cap 1) se gay ngoai le tran so:
# MARS dung chuong trinh va hien thong bao "arithmetic overflow".
        .text
        .globl main
main:
        li    $t0, 0x7FFFFFFF       # cap 1
        li    $t1, 0x00000001
        addu  $t2, $t0, $t1         # addu, cap 1
        jal   show
        li    $t0, 0xFFFFFFFF       # cap 2
        addu  $t2, $t0, $t1         # addu, cap 2
        jal   show
        add   $t2, $t0, $t1         # add, cap 2: khong co ngoai le
        jal   show
        li    $t0, 0x7FFFFFFF       # cap 1 lai
        add   $t2, $t0, $t1         # add, cap 1: ngoai le tran so
        jal   show                  # khong toi duoc dong nay
        li    $v0, 10               # thoat
        syscall

show:   move  $a0, $t2
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra
