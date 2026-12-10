my @a = ('ab', 'cd'); for my $e (@a, undef) { $e .= '!' if defined $e } print "[@a]\n";
