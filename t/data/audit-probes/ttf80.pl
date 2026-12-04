my $s = "aab"; my @p; while ($s =~ /a/g) { push @p, "@{[ pos($s) ]}" } print "@p\n";
