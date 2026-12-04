my $s = "aab"; my @p; while ($s =~ /a/g) { push @p, pos($s) + 0 } print "@p\n";
