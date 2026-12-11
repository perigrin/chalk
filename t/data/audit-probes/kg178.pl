sub g { $_[0] .= '!' } my %h = (ab => 'x', cd => 'y'); sub f { return ('ab', 'cd') } for my $e (f()) { g($h{$e}); print "[$e $h{$e}]" } print "[$h{ab}$h{cd}]\n";
