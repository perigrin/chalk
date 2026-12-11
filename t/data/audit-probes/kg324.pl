sub g { $_[0] .= '!' } my %h = (a => 'ab'); for my $e (@h{qw(a)}) { for (1) { g($e) } print "[$e]" } print "[$h{a}]\n";
