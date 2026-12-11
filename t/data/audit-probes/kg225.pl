my @a = ('ab', 'cd'); for my $e (@a) { my $c = sub { $e .= '!' }; print "<$e>"; $c->(); print "[$e]"; } print "[@a]\n";
