sub f { g(@_) } sub g { $_[0] = "w"; 1 } my $v = "o"; f($v); print "$v\n";
