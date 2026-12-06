my %x = (k => 1); local $x{k}; print $x{k}++ ? "t" : "f", $x{k}++ ? "t" : "f", "\n";
