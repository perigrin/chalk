my %x = (k => 1); local $x{k}; $x{k} += 1; print $x{k} // "u", "\n";
