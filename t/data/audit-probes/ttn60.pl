my $x = 1; my @l = map { undef $x; $_ // "u" } $x; print "@l\n";
