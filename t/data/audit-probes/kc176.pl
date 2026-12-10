my %h = (k => 'ab'); my $r = \%h; (my $x = $h{k}) .= 'z'; print "$x $h{k}\n";
