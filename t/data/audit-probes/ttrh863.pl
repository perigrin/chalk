my %x = (k => 1); local $x{k}; $x{k} .= "x"; print $x{k} // "u", "\n";
