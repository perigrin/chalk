my %h = (k => 'ab'); substr(my $x = $h{k}, 0, 1) = 'Z'; print "$x $h{k}\n";
