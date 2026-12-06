my %x = (k => "a"); $x{k}-- for 1 .. 3; print $x{k} // "u", "\n";
