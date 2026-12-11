my @a = ('ab', 'cd'); for my $e (@a) { { local $, = '-'; print $e, $e } $e .= '!'; print "[$e]" } print "[@a]\n";
