my $h = { k => 4 }; (my $x = $h->{k}) **= 2; (my $w = $h->{k}) <<= 2; print "$x $w $h->{k}\n";
