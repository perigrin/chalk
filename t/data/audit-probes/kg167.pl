sub g { $_[0] .= '!'; 'g' } my @a = ('ab', 'cd'); for my $e (@a) { my $s = sprintf("%s %s", $e, g($e)); print "<$s>[$e]" } print "[@a]\n";
