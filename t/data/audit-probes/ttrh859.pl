my %x = (k => 1); local $x{k}; $x{k}++ for 1 .. 3; print $x{k} // "u", "\n";
