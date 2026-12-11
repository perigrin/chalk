sub g { $_ .= '!' for @_ } my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { g($e); print "[$e]"; } print "[@a @b]\n";
