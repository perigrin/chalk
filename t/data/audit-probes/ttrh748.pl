my $x = {}; my $v = ($x->{a}{b}++, $x->{a}{b}++)[0]; print $v // "u", "\n";
