sub g { $_[0] .= '!' } my %h = (a => 'ab'); for my $e (values %h) { g($e); print "[$e]" } print "[$h{a}]\n";
