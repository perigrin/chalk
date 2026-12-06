my $x = {}; $x->{a}{b}-- for 1 .. 3; print $x->{a}{b} // "u", "\n";
