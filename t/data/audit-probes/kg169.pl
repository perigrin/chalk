sub g { $_[0] .= '!'; 'g' } my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { print "<", $e, g($e), ">"; print "[$e]" } print "[$h{a}$h{b}]\n";
