my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } ($cf->(), c())[0, 1]), "\n";
