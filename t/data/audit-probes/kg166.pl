sub g { $_[0] .= '!'; 'g' } my @a = ('ab', 'cd'); for my $e (@a) { my @r = ($e, g($e)); print "<@r>[$e]" } print "[@a]\n";
