my %h = (k => 0); (my $x = $h{k}) ||= 'd'; (my $w = $h{k}) //= 'd'; (my $u = $h{k}) &&= 'd'; print "$x $w $u $h{k}\n";
