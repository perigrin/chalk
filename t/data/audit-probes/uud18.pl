my @a = (1,2,3); my $r = \$a[2]; my $s = join ",", map { $_ // "u" } pop(@a), do { $$r = 9; "d" }; print "$s\n";
