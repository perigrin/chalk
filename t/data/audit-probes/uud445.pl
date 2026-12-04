my $x = "a"; my @l = (pos($x), $x =~ /a/g); print join(",", map { $_ // "u" } @l), "\n";
