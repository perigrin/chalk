my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } print join(",", map { c(); $_ // "u" } $x->()), "\n";
