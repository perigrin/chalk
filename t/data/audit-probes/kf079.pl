my @a = ('cd', 'ab'); for my $e (sort @a) { $e =~ tr/a-z/A-Z/; print "[$e]" } print "[@a]\n";
