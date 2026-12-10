my %h = (a => 'x'); my $r = \$h{a}; $h{a} .= 'y'; $$r .= 'z'; print "$h{a} $$r\n";
