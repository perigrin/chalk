my @o; OUTER: for my $i (1 .. 3) { for my $j (1 .. 3) { push @o, "$i$j"; next OUTER if $j == $i } } print "@o\n";
