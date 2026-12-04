my $r = {a => 1}; sub c { $r->{a} = 9; "c" } print join(",", map { $_ // "u" } ($r->{a}, c())[0, 1]), "\n";
