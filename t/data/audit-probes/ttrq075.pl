sub f { &g } sub g { $_[0] = "w"; 1 } my $v = "o"; f($v); print "$v\n";
