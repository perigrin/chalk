my $r = {a => 1}; sub c { $r->{a} = 9; "c" } my @l = map { $$_ } \($r->{a}, c()); print join(",", map { $_ // "u" } @l), "\n";
