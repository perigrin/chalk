my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } print sprintf("%s|%s", $d->{a}[0], c()), "\n";
