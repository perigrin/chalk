sub g { $_[0] .= '!' } my $x = 'ab'; for my $e (lc $x) { g($e); print "[$e $x]" } print "\n";
