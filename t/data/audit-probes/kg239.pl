sub h { $_[0] .= '!' } sub g { h($_[0]) } my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { g($e); print "[$e]"; } print "[$h{a}$h{b}]\n";
