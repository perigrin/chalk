my $h = { k => 'ab' }; (my $x = $h->{k}) .= 'z'; print "$x $h->{k}\n";
