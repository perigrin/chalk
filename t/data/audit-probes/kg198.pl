my @a = ('ab', 'cd'); for my $e (@a) { my $s = sprintf("<%s %s>", @a); $e .= '!'; print "$s[$e]" } print "[@a]\n";
