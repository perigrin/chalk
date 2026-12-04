my $s = "a1b2"; my @d; for (1..2) { $s =~ /(\d)/g; push @d, $1 } print "@d\n";
