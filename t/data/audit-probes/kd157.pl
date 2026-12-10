my %h = (k => 'v'); my $r = \$h{k}; $h{k} = 'new'; print "$$r\n"; $h{k} .= 'z'; print "$$r\n";
