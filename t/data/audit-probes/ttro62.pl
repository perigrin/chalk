package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ++${$_[0]} } package main; tie my $c, "Cnt"; sub f { "@_" } print f($c, $c), " ", f($c), "\n";
