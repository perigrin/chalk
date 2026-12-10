my %h = (k => 0); my $x; ($x = $h{k}) ||= 'q'; print "$x $h{k}\n";
