my @a = ('ab', 'cd'); for my $e (@a) { my $r = \substr($e, 0, 1); $$r = 'Q'; print "[$e]"; } print "[@a]\n";
