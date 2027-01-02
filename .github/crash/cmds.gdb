set pagination off
run 400
bt 12
info registers
x/40i $pc-120
info line *$pc
list *$pc
frame 1
info registers rip rsp rbp
x/30i $pc-90
