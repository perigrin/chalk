my $s = "aab"; my @p; while ($s =~ /a/g) { push @p, { at => pos($s) } } print join(",", map { $_->{at} } @p), "\n";
