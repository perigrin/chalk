my $s = "aab"; my @p; while ($s =~ /a/g) { my $q = [pos($s)]; push @p, $q->[0] } print "@p\n";
