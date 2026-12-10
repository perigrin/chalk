my %h = (k => 'ab'); my $r = \$h{k}; (my $x = $h{k}) .= 'z'; (my $w = $h{k}) =~ s/a/A/; print "$x $w $h{k}\n";
