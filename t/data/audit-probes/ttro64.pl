package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ++${$_[0]} } package main; our $g; tie $g, "Cnt"; print $g, $g, "\n"; untie $g; print defined $g ? "d" : "u", "\n";
