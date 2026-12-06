my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } print join(",", map { $_ // "u" } $x->(), c()), "\n";
