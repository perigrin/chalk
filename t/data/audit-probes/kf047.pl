my %h = (a => 'ab'); for my $e (values %h) { my $r = \$e; $$r .= '!'; print "[$e $h{a}]" } print "[$h{a}]\n";
