sub g { $_[0] .= '!'; $_[1] .= '?' } my %h = (ab => 'x', cd => 'y'); my @a = ('ab', 'cd'); for my $e (@a) { g($h{$e}, $e); print "[$e]" } print "[@a][$h{ab}$h{cd}]\n";
