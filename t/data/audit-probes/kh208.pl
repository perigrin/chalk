my @a = ('ab', 'cd'); for my $e (@a) { my $o = substr($e, 0, 1, 'Z'); print "[$o]" } print "[@a]\n";
