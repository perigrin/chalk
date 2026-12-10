my %h = (a => 'x'); my $r = \$h{a}; delete $h{a}; $$r .= 'z'; print $$r, exists $h{a} ? 1 : 0, "\n";
