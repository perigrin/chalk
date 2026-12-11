sub g { $_[0] .= '!' } my %h = (ab => 'x', cd => 'y'); my @a = ('ab', 'cd'); for my $e (@a) { g($h{$e}); print "[$e $h{$e}]" } print "[$h{ab}$h{cd}]\n";
