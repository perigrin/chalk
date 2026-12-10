my %h = (a => undef); for my $e (values %h) { $e //= 'z'; print "[$e]" } print "[$h{a}]\n";
