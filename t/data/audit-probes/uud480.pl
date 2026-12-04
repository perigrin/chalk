my $x = 1; my $r = \$x; my $s = join ",", map { $_ // "u" } ${$r}, do { $$r = 9; "d" }; print "$s\n";
