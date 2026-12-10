my %h = (k => 'ab'); my $r = \$h{k}; (my $x = $h{k}) .= 'z'; print "$x $h{k} $$r\n";
