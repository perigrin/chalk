my %h = (k => 1); my $r = \$h{k}; delete $h{k}; $$r = 3; print exists $h{k} ? 'e' : 'n', " $$r\n";
