my %h = (a => ''); for my $e (values %h) { $e ||= 'z'; print "[$e $h{a}]" } print "[$h{a}]\n";
