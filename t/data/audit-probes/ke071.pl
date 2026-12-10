my @a = ('ab', 'cd'); for my $i (0, 1) { for ($a[$i]) { s/^./X/; print "$a[0]$a[1] " } } print "\n";
