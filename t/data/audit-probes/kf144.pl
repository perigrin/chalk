sub g { $_[0] .= '!' } my $x = 'ab'; for my $e (my $y = $x) { g($e); print "[$e $y]" } print "\n";
