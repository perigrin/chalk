my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } my @l = [$cf->(), c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
