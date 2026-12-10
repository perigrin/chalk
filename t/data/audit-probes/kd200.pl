my %h = (a => 1); my $x = \$h{a}; for my $v ($$x) { $v .= 'z' } print "$h{a}\n";
