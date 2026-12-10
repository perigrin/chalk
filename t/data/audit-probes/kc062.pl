my %h = (k => 1); my $r = \$h{k}; %h = (k => 2); $$r = 7; print "$h{k} $$r\n";
