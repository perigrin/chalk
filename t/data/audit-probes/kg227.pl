sub run { $_[0]->() } my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my $c = sub { $e .= '!' }; run($c); print "[$e]"; } print "[@a @b]\n";
