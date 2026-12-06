my $r = \my $x; my @l = ($$r++, $$r++, $$r); print join(",", map { $_ // "u" } @l), "\n";
