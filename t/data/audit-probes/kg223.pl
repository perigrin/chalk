my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my $c = sub { $e .= '!' }; print "<$e>"; $c->(); print "[$e]"; } print "[@a @b]\n";
