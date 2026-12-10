sub g { $_[0] .= '!' } my %h = (a => 'ab'); for my $e (values %h) { g($e); print "[$e $h{a}]" } print "[$h{a}]\n";
