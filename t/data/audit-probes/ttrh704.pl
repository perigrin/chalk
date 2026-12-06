my $x = {}; my $v = ($x->{k}++, $x->{k}++)[0]; print $v // "u", "\n";
