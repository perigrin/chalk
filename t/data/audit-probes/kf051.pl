my %h = (a => 'ab'); my $r; for my $e (values %h) { $r = \$e } $$r .= '!'; print "[$h{a}]\n";
