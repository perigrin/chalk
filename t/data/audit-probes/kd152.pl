my %h = (a => { b => 'v' }); my $r = \$h{a}{b}; $h{a} = {}; $$r .= 'z'; print "$$r ", exists $h{a}{b} ? 1 : 0, "\n";
