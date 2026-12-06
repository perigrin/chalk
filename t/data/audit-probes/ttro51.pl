package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ${$_[0]}++ } sub STORE { ${$_[0]} = $_[1] } package main; tie my $c, "Cnt"; $c = 10; my $x = $c + $c; print "$x\n";
