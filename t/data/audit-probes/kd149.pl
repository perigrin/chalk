my %h = (k => 'v'); my $r = \$h{k}; %h = (); $$r .= 'z'; print "$$r ", scalar(keys %h), "\n";
