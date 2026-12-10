my @a = ('ab'); my @b = ('cd'); my $c = 0; for my $e (@{ $c ? \@a : \@b }) { $e =~ s/./X/; print "[$e]" } print "[@a @b]\n";
