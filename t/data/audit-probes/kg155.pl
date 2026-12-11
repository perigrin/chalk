my @a = ('ab', undef); for my $e (@a) { printf "<%s>", $e // 'z'; $e .= '!'; print "[$e]" } print "[@a]\n";
