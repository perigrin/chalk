sub g { $_[0] .= '!'; 'g' } my @a = ('ab', 'cd'); for my $e (@a) { print join(",", $e, g($e)); print "[$e]" } print "[@a]\n";
