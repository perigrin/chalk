my @r; for my $d (2, 1, 0, 4) { my $r = eval { 12 / $d } // 'X'; push @r, $r } print "@r\n";
