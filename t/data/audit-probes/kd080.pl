my %h = (k => 'ab'); my $x = ($h{k} .= 'z'); $x .= 'y'; print "$x $h{k}\n";
