my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } print join(",", map { $_ // "u" } ($d->{a}[0], c())[0, 1]), "\n";
