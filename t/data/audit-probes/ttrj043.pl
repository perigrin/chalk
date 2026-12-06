my $x = 1; my @l = map { $x = undef; $_ // "u" } $x; print "@l\n";
