use v5.38; sub f ($s) { my @w; for my $w (split /,/, $s) { $w =~ s/^\s+//; push @w, $w } "@w" } print f('a, b'), "\n";
