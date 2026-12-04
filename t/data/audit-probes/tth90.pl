my $x = "X"; my @y = (1, 2); my $t = <<"E1" . <<'E2' . <<E3;
a ${\ "b"} @{[ 1 + 1 ]} $x
E1
c $x @y
E2
d\te @y
E3
print $t;
