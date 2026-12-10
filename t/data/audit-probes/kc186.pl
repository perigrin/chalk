my %h = (k => 'ab'); (my $x = uc $h{k}) .= 'z'; (my $w = $h{k} . '') .= 'y'; print "$x $w $h{k}\n";
