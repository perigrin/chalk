my @r; for my $i (1..3) { eval { die "e$i\n" if $i == 2; push @r, "ok$i"; 1 } or do { chomp(my $e = $@); push @r, "c$e" } } print "@r\n";
