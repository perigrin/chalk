my %h = (k => 'ab'); for ((my $x = $h{k})) { $_ .= 'z'; print "$x " } print "$h{k}\n";
