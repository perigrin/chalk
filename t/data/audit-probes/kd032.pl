my %h = (k => 'a'); my $x; ($x = $h{k}) &&= 'q'; print "$x $h{k}\n";
