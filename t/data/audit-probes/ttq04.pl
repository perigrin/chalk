our $x = 1; { local $x; my $v = $x++; print defined $v ? "d$v" : "u", "$x\n"; }
