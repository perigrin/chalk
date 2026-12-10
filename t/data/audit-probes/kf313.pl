sub g { $_[0] .= '!' } my %h = (a => 'ab', b => 'cd'); g($_) for @h{qw(a b)}; print "[$h{a}$h{b}]\n";
