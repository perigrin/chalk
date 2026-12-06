package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ++${$_[0]} } package main; tie my $c, "Cnt"; my $v = $c; $v = $c; print $c, "\n";
