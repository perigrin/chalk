package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ++${$_[0]} } package main; tie my $c, "Cnt"; my $s = 0; $s += $c for 1 .. 3; print "$s\n";
