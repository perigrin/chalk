my %x = (k => 1); local $x{k}; my $s = "v=" . $x{k}++ . ";"; print "$s\n";
