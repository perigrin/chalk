my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my $r = \substr($e, 0, 1); $$r = 'Q'; print "[$e]"; } print "[@a @b]\n";
