my @a = ('ab', 'cd'); my $c = 0; for my $e ($c ? () : @a) { $e =~ tr/a/A/; print "[$e]" } print "[@a]\n";
