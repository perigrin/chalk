sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); my $t = 1; for my $e (@a) { g($t && $e); print "[$e]" } print "[@a]\n";
