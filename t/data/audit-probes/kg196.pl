sub g { $_[0] .= '!'; 'g' } my @a = ('ab', 'cd'); my $c = 1; for my $e (@a) { printf "<%s %s>", ($c ? g($e) : 'n'), $e; print "[$e]" } print "[@a]\n";
