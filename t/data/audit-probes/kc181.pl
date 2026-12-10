my %h = (k => 'ab'); sub g { $h{k} } (my $x = $h{k}) .= 'z'; print "$x ", g(), "\n";
