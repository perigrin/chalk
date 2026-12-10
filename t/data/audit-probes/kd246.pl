my @q = ('ab', 'cd'); my @o; while (defined(my $l = shift @q)) { (my $t = $l) =~ s/^./X/; push @o, $t } print "@o\n";
