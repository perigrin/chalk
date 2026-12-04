my @a = (1,2,3); my $r = \$a[1]; my $s = join ",", map { $_ // "u" } splice(@a, 1, 1), do { $$r = 9; "d" }; print "$s\n";
