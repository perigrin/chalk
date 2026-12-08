my @o; for my $i (1 .. 4) { eval { die "odd\n" if $i % 2; 1 } or next; push @o, $i } print "@o\n";
