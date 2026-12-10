my @a = ('ab', 'cd'); my $c = 1; for my $e ($c ? @a : ()) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
