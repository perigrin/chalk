my @r; for my $n (1..6) { push @r, $n if ($n % 2 == 0) .. ($n % 3 == 0); } print "@r\n";
