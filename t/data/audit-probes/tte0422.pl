my $r = [1, 2]; my $keep = $r; sub c { $r = [7, 8]; "c" } my @l = map { $$_ } \($r->@*, c()); print join(",", map { $_ // "u" } @l), "\n";
