my @r; for my $n (1..5) { my $f = ($n == 2) .. ($n == 4); push @r, "[$f]"; } print "@r\n";
