my %x = (k => "a"); my $s = "v=" . $x{k}++ . ";"; print "$s\n";
