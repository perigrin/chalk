{ local $/ = ""; my $s = "a\n\n\n"; chomp $s; print length($s), "\n" }
