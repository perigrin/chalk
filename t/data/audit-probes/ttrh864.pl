my %x = (k => 1); local $x{k}; my $v = ($x{k}++, $x{k}++)[0]; print $v // "u", "\n";
