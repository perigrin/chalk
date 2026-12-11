sub g { $_[0] .= '!' } my $c = 1; my @a = ('ab', 'cd'); for my $e (@a) { g($c ? $e : my $t); print "[$e]" } print "[@a]\n";
