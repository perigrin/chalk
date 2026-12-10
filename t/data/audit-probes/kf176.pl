my @a = ('ab', 'cd'); for my $e (@a, 1) { $e =~ tr/a-z/A-Z/ unless $e eq '1'; print "[$e]" } print "[@a]\n";
