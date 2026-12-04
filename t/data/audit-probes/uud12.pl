my @a = (1,2,3); my $r = \$a[0]; my $s = join ",", map { $_ // "u" } shift(@a), do { $$r = 9; "d" }; print "$s\n";
