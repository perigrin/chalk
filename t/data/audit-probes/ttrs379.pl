package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ++${$_[0]} } package main; tie my $c, "Cnt"; my $i = 0; while ($i++ < 3) { my $v = $c } print $c, "\n";
