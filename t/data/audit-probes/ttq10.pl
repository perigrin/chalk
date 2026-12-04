my $u; my @l = ($u++, $u++); print join(",", map { $_ // "u" } @l), "\n";
