my $s = "abc"; my @o; while ($s =~ /(.)/g) { push @o, "$1@{[pos $s]}" } print "@o\n";
