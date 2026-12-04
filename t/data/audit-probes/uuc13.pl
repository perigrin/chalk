my @r; for my $n (1..5) { push @r, $n if ($n == 2) .. ($n == 4); } print "@r\n";
