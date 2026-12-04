my $s = "aab"; my @p; while ($s =~ /a/g) { push @p, [pos($s)] } print join(",", map { $_->[0] } @p), "\n";
