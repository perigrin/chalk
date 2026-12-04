my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } my $s = $d->{a}[0] . "," . c(); print "$s\n";
