sub g { $_[0] .= '!' } my @a = ('ab', 'cd'); my $u = ''; for my $e (@a) { g($u || $e); print "[$e]" } print "[@a]\n";
